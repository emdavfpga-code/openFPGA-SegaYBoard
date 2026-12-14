`timescale 1ns/1ps
import yb_pkg::*;
module loadtest;
reg clk_sys=0,clk_74a=0,bridge_wr=0,reset_n=0,dataslot_allcomplete=0;
always #10 clk_sys=~clk_sys;
always #6.734 clk_74a=~clk_74a;
reg [31:0] bridge_addr,bridge_wr_data;
wire ioctl_download,ioctl_wr,ioctl_wait,overflow,req,loaded;
wire [26:0] ioctl_addr;
wire [15:0] ioctl_index,ioctl_dout,din;
wire [24:1] addr;
wire [1:0] be;
wire board_desc_t desc;
reg [3:0] latency=0;
reg [7:0] buf8[0:32831];
integer game;
integer fd,i,count=0;
yb_cart_input cart(.pll_locked(reset_n),.ioctl_overflow(overflow),.*);
yb_rom_loader l(.clk(clk_sys),.rst(!reset_n),.mem_ready(1'b1),.ioctl_index(ioctl_index[7:0]),.sdr_wr_req(req),.sdr_wr_ack(latency==7),.sdr_wr_addr(addr),.sdr_wr_din(din),.sdr_wr_be(be),.rom_loaded(loaded),.board_desc(desc),.*);
always @(posedge clk_sys) begin
 if(req) latency<=latency+1;else latency<=0;
 if(req && latency==7) begin
 if(addr!==count || be!==3 || din!=={buf8[65+count*2],buf8[64+count*2]}) $fatal(1,"mismatch %d",count);
 count=count+1;
 end
end
initial begin
 if(!$value$plusargs("game=%d",game)) $fatal;
 for(i=0;i<32832;i=i+1) buf8[i]=(i*157)^(i>>5);
 buf8[0]=game;case(game) 1:buf8[6]=2;2,4:buf8[6]=1;default:buf8[6]=game;endcase buf8[7]=8'haa;
 repeat(32) @(negedge clk_74a);reset_n=1;repeat(32)@(negedge clk_74a);
 for(i=0;i<32832;i=i+4) begin
 bridge_addr=32'h10000000+i;bridge_wr_data={buf8[i],buf8[i+1],buf8[i+2],buf8[i+3]};
 bridge_wr=1;@(negedge clk_74a);bridge_wr=0;repeat(25)@(negedge clk_74a);
 end
 dataslot_allcomplete=1;repeat(100000)@(negedge clk_sys);
 if(!loaded || count!=16384 || overflow || desc.game_id!==buf8[0] || desc.ana_mode!==buf8[6][2:0])$fatal(1,"bad load");
 $display("PASS game %d 32768 bytes, payload + address + descriptor + completion",desc.game_id);$finish;
end
endmodule


