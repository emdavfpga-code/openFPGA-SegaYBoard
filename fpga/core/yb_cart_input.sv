// EmDav Sega Y Board. APF slot 1 to 16-bit ROM bus.
// The FPGA FIFO crosses clocks. A bubble after each strobe gives
// the memory controller a cycle to assert backpressure.
module yb_cart_input(
 input wire clk_74a, clk_sys, pll_locked, bridge_wr, dataslot_allcomplete, ioctl_wait,
 input wire [31:0] bridge_addr, bridge_wr_data,
 output wire [15:0] ioctl_index,
 output reg [15:0] ioctl_dout=0,
 output reg [26:0] ioctl_addr=0,
 output reg ioctl_download=0, ioctl_wr=0,
 output wire ioctl_overflow
);
assign ioctl_index=16'd0;
wire push=bridge_wr && bridge_addr[31:28]==4'h1;
wire full,empty;
wire [56:0] word;
reg sending=0, lost=0, done_prev=0;
always @(posedge clk_74a) begin
 done_prev<=dataslot_allcomplete;
 if(!pll_locked) begin sending<=0;lost<=0;end
 else begin
  if(push) sending<=1;
  if(dataslot_allcomplete && !done_prev) sending<=0;
  if(push && full) lost<=1;
 end
end
reg [3:0] active=0;
reg [2:0] error_pipe=0;
reg second=0;
wire accept=!empty && !ioctl_wait && !ioctl_wr;
dcfifo #(
 .intended_device_family("Cyclone V"), .lpm_numwords(4096),
 .lpm_width(57), .lpm_widthu(12), .lpm_showahead("ON"),
 .use_eab("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
 .read_aclr_synch("ON"),.write_aclr_synch("ON"),
 .overflow_checking("ON"), .underflow_checking("ON")
) queue (
 .aclr(!pll_locked),.wrclk(clk_74a),.rdclk(clk_sys),
 .data({bridge_addr[26:2],bridge_wr_data}),.wrreq(push && !full),
 .rdreq(accept && second),.q(word),.rdempty(empty),.wrfull(full)
);
assign ioctl_overflow=error_pipe[2];
always @(posedge clk_sys) begin
 active<={active[2:0],sending};
 error_pipe<={error_pipe[1:0],lost};
 ioctl_download<=|active[3:2] || !empty || ioctl_wr || second;
 ioctl_wr<=accept;
 if(!pll_locked) begin second<=0;ioctl_wr<=0;ioctl_download<=0;end
 else if(accept) begin
  ioctl_addr<={word[56:32],second,1'b0};
  ioctl_dout<=second ? {word[7:0],word[15:8]} : {word[23:16],word[31:24]};
  second<=!second;
 end
end
endmodule
