module tb;
 reg clk=0,clk_74a=0,bridge_wr=0,ready=0,enable=1,vb=0,ywrite=0;
 reg [31:0] bridge_addr=0,bridge_wr_data=0;reg [7:0] id=0;reg [15:0] nv_q=0,yaddr=0,ydat=0;reg [1:0] ybe=3;
 wire [15:0] yrdata,nv_data;wire [12:0] nv_addr;wire [31:0] save_q;wire selected,freeze,starting,nv_load;
 always #10 clk=~clk;always #7 clk_74a=~clk_74a;
 yb_scores d(.*);
 reg [15:0] rail[0:8191];reg [15:0] tmp;
 always @(posedge clk) begin if(nv_load)rail[nv_addr]<=nv_data;tmp<=rail[nv_addr];nv_q<=tmp;end
 task send(input [15:0] a,input [15:0] x);begin @(negedge clk);yaddr=a;ydat=x;ywrite=1;@(negedge clk);ywrite=0;end endtask
 task tick;begin @(negedge clk);vb=1;@(negedge clk);vb=0;repeat(1200)@(negedge clk);end endtask
 task boot(input [7:0] game);begin
 ready=0;id=game;repeat(4)@(negedge clk);ready=1;repeat(6)@(negedge clk);
 if(id==0)begin send('he400,0);send('he436,1);end
 if(id==1)begin send('hfa16,'h0200);send('hfba4,'h08ab);end
 if(id==2)begin send('hfa00,'h0200);send('hfa4a,'h5000);send('hfaec,4);end
 end endtask
 integer i,j;reg [15:0] mid;
 initial begin
 for(i=0;i<4608;i=i+1)begin @(negedge clk_74a);bridge_wr=1;bridge_addr='h60000000+i*4;bridge_wr_data=i==7?'h1234abcd:0;end
 @(negedge clk_74a);bridge_wr=0;
 for(j=0;j<3;j=j+1)begin
 for(i=0;i<3;i=i+1)begin
 enable=j!=1;boot(i);mid=i==0?'he424:'hfa24;send(mid,0);repeat(10)tick;
 yaddr=mid;repeat(4)@(negedge clk);
 if(j>0 && yrdata!==('hba20+i)) $fatal(1,"bad restore %d %h",i,yrdata);
 if(j==1 && i==1)begin yaddr='hfba4;repeat(4)@(negedge clk);if(yrdata!=='h08ab)$fatal;end
 send(mid,j==0?'hba20+i:'hcafe);tick;
 end end
 boot(3);repeat(33000)@(negedge clk);if(starting || rail[14]!==16'h1234 || rail[15]!==16'habcd)$fatal(1,"rail boot");
 rail[15]='hff66;tick;repeat(33000)@(negedge clk);ready=0;bridge_addr='h6000001c;
 repeat(8)@(negedge clk_74a);if(save_q!==32'h1234ff66)$fatal(1,"rail save %h",save_q);
 boot(4);tick;if(selected || starting || freeze)$fatal;
 $display("PASS separate GF2/PD/GLOC score tables, restore with autosave off, Rail battery read/write, Strike Fighter bypass");$finish;
 end
endmodule
