// EmDav experimental Pocket adapter. clk = 50 MHz. Request held until ACK.
// Each master owns one slot in the response vector. Order Y,X,main.
module yb_local_sram(
 input wire clk,reset, input wire [2:0] req,wr,
 input wire [50:0] addr,input wire [47:0] din,input wire [5:0] be,
 output reg [2:0] ack,output reg [47:0] dout,
 output reg [16:0] sram_a,inout wire [15:0] sram_dq,
 output reg sram_oe_n,sram_we_n,sram_ub_n,sram_lb_n);
 reg [1:0] turn,owner,sel;
 reg [2:0] phase;
 reg drive;
 reg [15:0] data;
 wire [2:0] pending=req & ~ack;
 assign sram_dq=drive ? data : 16'hzzzz;
 always @* begin
   case(turn)
    1: sel=pending[1]?1:pending[2]?2:0;
    2: sel=pending[2]?2:pending[0]?0:1;
    default: sel=pending[0]?0:pending[1]?1:2;
   endcase
 end
 reg [16:0] clear_addr=0;
 reg [2:0] clear_step=0;
 always @(posedge clk) begin
  if(clear_addr < 17'h12000) begin
   phase<=0; ack<=0; turn<=0; drive<=1; sram_oe_n<=1; data<=0;
   sram_a<=clear_addr; sram_ub_n<=0; sram_lb_n<=0;
   sram_we_n<=!(clear_step>=1 && clear_step<=3);
   if(clear_step==4) begin clear_step<=0; clear_addr<=clear_addr+1'b1; end
   else clear_step<=clear_step+1'b1;
  end else
  if(reset) begin
   phase<=0; ack<=0; turn<=0; drive<=0; sram_we_n<=1; sram_oe_n<=1;
   sram_ub_n<=1; sram_lb_n<=1; sram_a<=0; dout<=0; data<=0; owner<=0;
  end else begin
   ack<=ack & req;
   case(phase)
    0: if(|pending) begin
     owner<=sel; turn<=sel==2?0:sel+1'b1;
     sram_a<=addr[17*sel+:17]; data<=din[16*sel+:16]; drive<=wr[sel];
     {sram_ub_n,sram_lb_n}<=wr[sel]?~be[2*sel+:2]:2'b00;
     sram_oe_n<=wr[sel]; phase<=1;
    end else begin drive<=0; sram_ub_n<=1; sram_lb_n<=1; end
    1: begin sram_we_n<=~drive; phase<=2; end
    2: phase<=3;
    3: phase<=4;
    4: begin
     sram_we_n<=1; sram_oe_n<=1;
     if(!drive) dout[16*owner+:16]<=sram_dq;
     ack[owner]<=req[owner]; phase<=0;
    end
    default: phase<=0;
   endcase
  end
 end
endmodule
