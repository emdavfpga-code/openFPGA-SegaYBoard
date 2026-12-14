// EmDav Y Board. One Pocket file: Rail Chase battery RAM, three separate
// 512-byte Y-CPU pages, padding. APF word order is big endian.
// Readback memory has a bridge port and a game port, never used concurrently
// for writes. The game is held in reset during initial Rail Chase copy.
module yb_scores(
 input wire clk,clk_74a,bridge_wr,input wire [31:0] bridge_addr,bridge_wr_data,
 output reg [31:0] save_q, input wire ready, enable, input wire [7:0] id,
 input wire vb, input wire [15:0] nv_q,output wire [12:0] nv_addr,
 output wire nv_load,output wire [15:0] nv_data,output wire starting,
 input wire [15:0] yaddr,ydat,input wire [1:0] ybe,input wire ywrite,
 output wire [15:0] yrdata,output wire selected,output wire freeze);
 (* ramstyle="M10K, no_rw_check" *) reg [15:0] hi[0:4607];
 (* ramstyle="M10K, no_rw_check" *) reg [15:0] lo[0:4607];
 wire [12:0] ba=bridge_addr[14:2];
 wire hit=bridge_addr[31:16]==16'h6000 && ba<4608;
 always @(posedge clk_74a) begin
   if(hit && bridge_wr) begin hi[ba]<=bridge_wr_data[31:16];lo[ba]<=bridge_wr_data[15:0]; end
   else save_q<={hi[ba],lo[ba]};
 end
 reg [13:0] ptr=0;
 reg [15:0] hq,lq;
 reg [3:0] state=0;
 localparam IDLE=0,BOOT=1,WAITVB=2,VALIDATE=3,RESTORE=4,COPY=5,TAG=6,RAIL=7;
 reg [2:0] phase=0;
 reg vb0=0, restored=0;
 wire rail=id==3;
 wire [12:0] a=ptr[13:1];
 wire [15:0] word_q=ptr[0]?lq:hq;
 assign starting=rail && (state==IDLE || state==BOOT);
 assign nv_load=state==BOOT && phase==3;
 assign nv_data=word_q;
 assign nv_addr=ptr[12:0];
 // A single game owns the shadow page. Use its low nine address bits.
 assign selected=id<=2 && yaddr[15:9]==(id==0?7'h72:7'h7d);
 wire [7:0] first=id==1?8'h0b:0;
 wire [7:0] last=id==0?8'h1b:id==1?8'hd2:8'h76;
 wire [13:0] base={4'b1000,id[1:0],8'b0};
 wire [15:0] tag=16'h5900|{8'd0,id};
 reg [7:0] upper[0:255],lower[0:255];
 reg [15:0] shadow_q;
 assign yrdata=shadow_q;
 assign freeze=state==VALIDATE || state==RESTORE || state==COPY || state==TAG;
 wire restore_we=state==RESTORE && phase==3;
 wire [7:0] ix=freeze?ptr[7:0]:yaddr[8:1];
 wire [15:0] din=restore_we?word_q:ydat;
 wire cpu_we=ywrite && selected && !freeze;
 wire uh=restore_we || (cpu_we && ybe[1]);
 wire ul=(restore_we && !(id==1 && ix==last)) || (cpu_we && ybe[0]);
 reg [7:0] startbyte=0,endbyte=0,midbyte=0;
 wire sig=id==0?(startbyte==0 && endbyte==1):id==1?(startbyte==2 && endbyte==8):
          (startbyte==2 && endbyte==4 && midbyte==8'h50);
 always @(posedge clk) begin
   if(uh) upper[ix]<=din[15:8];
   if(ul) lower[ix]<=din[7:0];
   shadow_q<={upper[ix],lower[ix]};
   if(uh && ix==first) startbyte<=din[15:8];
   if(ix==last && (id==1?uh:ul)) endbyte<=id==1?din[15:8]:din[7:0];
   if(ix==8'h25 && uh) midbyte<=din[15:8];
 end
 wire store=ready && enable && phase==3 && (state==RAIL || state==COPY || state==TAG);
 wire [15:0] data=state==RAIL?nv_q:state==COPY?shadow_q:tag;
 always @(posedge clk) begin
   if(!store) begin hq<=hi[a];lq<=lo[a];end
   if(store && !ptr[0]) hi[a]<=data;
   if(store && ptr[0]) lo[a]<=data;
 end
 reg [2:0] stable=0;
 always @(posedge clk) begin
   vb0<=vb;
   if(!ready) begin state<=IDLE;ptr<=0;phase<=0;stable<=0;restored<=0;end
   else case(state)
    IDLE: begin state<=rail?BOOT:WAITVB;ptr<=0;phase<=0;end
    WAITVB: if(vb && !vb0) begin
      phase<=0;
      if(rail && enable) begin ptr<=0; state<=RAIL;end
      else if(id<=2) begin
        if(!sig) stable<=0;
        else if(stable!=7) stable<=stable+1'b1;
        else if(!restored) begin ptr<=base+255;state<=VALIDATE;end
        else if(enable) begin ptr<=base+{6'd0,first};state<=COPY;end
      end
    end
    default: if(phase!=3) phase<=phase+1'b1;
    else begin
      phase<=0;
      case(state)
       BOOT,RAIL: if(ptr==8191) state<=WAITVB;else ptr<=ptr+1'b1;
       VALIDATE: begin restored<=1;ptr<=base+{6'd0,first};state<=word_q==tag?RESTORE:WAITVB;end
       RESTORE,COPY: if(ptr[7:0]==last) begin ptr<=base+255;state<=state==COPY?TAG:WAITVB;end
                     else ptr<=ptr+1'b1;
       default: state<=WAITVB;
      endcase
    end
   endcase
 end
endmodule
