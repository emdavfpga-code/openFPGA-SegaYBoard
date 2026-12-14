module size_test;
reg clk_74a=0,dataslot_allcomplete=0;
always #7 clk_74a=~clk_74a;
wire [9:0] datatable_addr;
wire [31:0] datatable_data;
wire datatable_wren;
reg [31:0] mem[0:255],datatable_q;
reg [7:0] index;
integer hits=0,target,i;
yb_score_size dut(.*);
always @(posedge clk_74a) begin
 index<=datatable_addr[7:0];
 datatable_q<=mem[index];
 if(datatable_wren) begin
  if(datatable_addr!==2*target+1 || datatable_data!==18432 || target<0) $fatal(1,"wrong write");
  hits<=hits+1;
 end
end
task run(input integer position);
begin
 @(negedge clk_74a);dataslot_allcomplete=0;
 repeat(8) @(negedge clk_74a);
 hits=0;target=position;
 for(i=0;i<256;i=i+1) mem[i]=0;
 mem[1]=91;
 if(target>=0) mem[2*target]=91;
 dataslot_allcomplete=1;
 repeat(800) @(negedge clk_74a);
 if(hits!=(target>=0)) $fatal(1,"wrong commit count %d for %d",hits,target);
end
endtask
initial begin run(2);run(-1);run(0);run(127);run(2);
 $display("PASS score size slot 91: missing, first, third, last, repeated load");$finish;end
endmodule
