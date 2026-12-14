// APF exposes (slot ID, byte count) pairs. Allow registered RAM reads
// to settle before checking the ID. Only slot 91 owns score storage.
module yb_score_size(
 input wire clk_74a, dataslot_allcomplete,
 input wire [31:0] datatable_q,
 output wire [9:0] datatable_addr,
 output wire [31:0] datatable_data,
 output wire datatable_wren
);
reg [6:0] entry=0;
reg [2:0] phase=0;
reg [15:0] settle=0;
wire [6:0] next_entry;
assign next_entry[0]=~entry[0];
genvar bitno;
generate for(bitno=1;bitno<7;bitno=bitno+1) begin : next_slot
 assign next_entry[bitno]=entry[bitno] ^ (&entry[bitno-1:0]);
end endgenerate
localparam WAIT_HOST=0, FETCH=1, DELAY=2, CHECK_ID=3, COMMIT=4, DONE=5;
always @(posedge clk_74a) begin
 if (!dataslot_allcomplete) begin
  entry<=0; phase<=WAIT_HOST; settle<=0;
 end else case(phase)
  WAIT_HOST: if (&settle) phase<=FETCH; else settle<={settle[14:0],1'b1};
  FETCH: phase<=DELAY;
  DELAY: phase<=CHECK_ID;
  CHECK_ID: if (datatable_q==32'd91) phase<=COMMIT;
            else if (entry==127) phase<=DONE;
            else begin entry<=next_entry; phase<=FETCH; end
  default: phase<=DONE;
 endcase
end
assign datatable_wren=(phase==COMMIT) && dataslot_allcomplete;
assign datatable_addr={2'b00,entry,datatable_wren};
assign datatable_data=32'd18432;
endmodule
