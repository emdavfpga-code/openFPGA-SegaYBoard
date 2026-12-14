//============================================================================
//  Sega Y Board - Analogue Pocket openFPGA top level
//  Board RTL: rossops (Arcade-SegaYBoard_MiSTer). Wrapper adapted from the EmDav Namco System 2 port.
//  Pocket APF wrapper: EmDav
//============================================================================
`default_nettype none

module core_top (
input   wire            clk_74a,
input   wire            clk_74b,

inout   wire    [7:0]   cart_tran_bank2,
output  wire            cart_tran_bank2_dir,
inout   wire    [7:0]   cart_tran_bank3,
output  wire            cart_tran_bank3_dir,
inout   wire    [7:0]   cart_tran_bank1,
output  wire            cart_tran_bank1_dir,
inout   wire    [7:4]   cart_tran_bank0,
output  wire            cart_tran_bank0_dir,
inout   wire            cart_tran_pin30,
output  wire            cart_tran_pin30_dir,
output  wire            cart_pin30_pwroff_reset,
inout   wire            cart_tran_pin31,
output  wire            cart_tran_pin31_dir,

input   wire            port_ir_rx,
output  wire            port_ir_tx,
output  wire            port_ir_rx_disable,

inout   wire            port_tran_si,
output  wire            port_tran_si_dir,
inout   wire            port_tran_so,
output  wire            port_tran_so_dir,
inout   wire            port_tran_sck,
output  wire            port_tran_sck_dir,
inout   wire            port_tran_sd,
output  wire            port_tran_sd_dir,

output  wire    [21:16] cram0_a,
inout   wire    [15:0]  cram0_dq,
input   wire            cram0_wait,
output  wire            cram0_clk,
output  wire            cram0_adv_n,
output  wire            cram0_cre,
output  wire            cram0_ce0_n,
output  wire            cram0_ce1_n,
output  wire            cram0_oe_n,
output  wire            cram0_we_n,
output  wire            cram0_ub_n,
output  wire            cram0_lb_n,

output  wire    [21:16] cram1_a,
inout   wire    [15:0]  cram1_dq,
input   wire            cram1_wait,
output  wire            cram1_clk,
output  wire            cram1_adv_n,
output  wire            cram1_cre,
output  wire            cram1_ce0_n,
output  wire            cram1_ce1_n,
output  wire            cram1_oe_n,
output  wire            cram1_we_n,
output  wire            cram1_ub_n,
output  wire            cram1_lb_n,

output  wire    [12:0]  dram_a,
output  wire    [1:0]   dram_ba,
inout   wire    [15:0]  dram_dq,
output  wire    [1:0]   dram_dqm,
output  wire            dram_clk,
output  wire            dram_cke,
output  wire            dram_ras_n,
output  wire            dram_cas_n,
output  wire            dram_we_n,

output  wire    [16:0]  sram_a,
inout   wire    [15:0]  sram_dq,
output  wire            sram_oe_n,
output  wire            sram_we_n,
output  wire            sram_ub_n,
output  wire            sram_lb_n,

input   wire            vblank,

output  wire            dbg_tx,
input   wire            dbg_rx,
output  wire            user1,
input   wire            user2,
inout   wire            aux_sda,
output  wire            aux_scl,
output  wire            vpll_feed,

output  reg    [23:0]  video_rgb,
output  wire            video_rgb_clock,
output  wire            video_rgb_clock_90,
output  reg            video_de,
output  reg            video_skip,
output  reg            video_vs,
output  reg            video_hs,

output  wire            audio_mclk,
input   wire            audio_adc,
output  wire            audio_dac,
output  wire            audio_lrck,

output  wire            bridge_endian_little,
input   wire    [31:0]  bridge_addr,
input   wire            bridge_rd,
output  reg     [31:0]  bridge_rd_data,
input   wire            bridge_wr,
input   wire    [31:0]  bridge_wr_data,

input   wire    [31:0]  cont1_key,
input   wire    [31:0]  cont2_key,
input   wire    [31:0]  cont3_key,
input   wire    [31:0]  cont4_key,
input   wire    [31:0]  cont1_joy,
input   wire    [31:0]  cont2_joy,
input   wire    [31:0]  cont3_joy,
input   wire    [31:0]  cont4_joy,
input   wire    [15:0]  cont1_trig,
input   wire    [15:0]  cont2_trig,
input   wire    [15:0]  cont3_trig,
input   wire    [15:0]  cont4_trig
);

// ---------------------------------------------------------------- safe tie-offs
assign port_ir_tx = 1'b0;
assign port_ir_rx_disable = 1'b1;
assign bridge_endian_little = 1'b0;
assign cart_tran_bank3 = 8'hzz;  assign cart_tran_bank3_dir = 1'b0;
assign cart_tran_bank2 = 8'hzz;  assign cart_tran_bank2_dir = 1'b0;
assign cart_tran_bank1 = 8'hzz;  assign cart_tran_bank1_dir = 1'b0;
assign cart_tran_bank0 = 4'hf;   assign cart_tran_bank0_dir = 1'b1;
assign cart_tran_pin30 = 1'b0;   assign cart_tran_pin30_dir = 1'bz;
assign cart_pin30_pwroff_reset = 1'b0;
assign cart_tran_pin31 = 1'bz;   assign cart_tran_pin31_dir = 1'b0;
assign port_tran_so = 1'bz;      assign port_tran_so_dir = 1'b0;
assign port_tran_si = 1'bz;      assign port_tran_si_dir = 1'b0;
assign port_tran_sck = 1'bz;     assign port_tran_sck_dir = 1'b0;
assign port_tran_sd = 1'bz;      assign port_tran_sd_dir = 1'b0;

assign dbg_tx = 1'bZ; assign user1 = 1'bZ; assign aux_scl = 1'bZ; assign vpll_feed = 1'bZ;

// ---------------------------------------------------------------- clocks
wire clk_sys;          // 50 MHz
wire clk_sd;           // 100 MHz
wire clk_vid;          //  6.25 MHz
wire clk_vid_90;       //  6.25 MHz, 90 deg
wire clk_sdo;          // 100 MHz, 216 deg (SDRAM pin clock)
wire pll_core_locked;

mf_pllbase mp1 (
    .refclk   ( clk_74a ),
    .rst      ( 1'b0 ),
    .outclk_0 ( clk_sys ),
    .outclk_1 ( clk_sd ),
    .outclk_2 ( clk_vid ),
    .outclk_3 ( clk_vid_90 ),
    .outclk_4 ( clk_sdo ),
    .locked   ( pll_core_locked )
);

// SDRAM clock: clk_sdo (216 deg) via DDIO (closes setup & hold on AS4C32M16MSA-6BIN)
altddio_out #(
    .extend_oe_disable("OFF"), .intended_device_family("Cyclone V"), .invert_output("OFF"),
    .lpm_hint("UNUSED"), .lpm_type("altddio_out"), .oe_reg("UNREGISTERED"),
    .power_up_high("OFF"), .width(1)
) sdramclk_ddr (
    .datain_h(1'b1), .datain_l(1'b0), .outclock(clk_sdo), .dataout(dram_clk),
    .aclr(1'b0), .aset(1'b0), .oe(1'b1), .outclocken(1'b1), .sclr(1'b0), .sset(1'b0)
);

// Power-on reset for SDRAM/mem/filter (clk_sys domain)
reg [3:0] por_cnt = 4'd0;
reg       por_rst = 1'b1;
reg [2:0] lock_s  = 3'b000;
always @(posedge clk_sys) begin
    lock_s <= {lock_s[1:0], pll_core_locked};
    if (!lock_s[2]) begin
        por_cnt <= 4'd0;
        por_rst <= 1'b1;
    end else if (por_rst) begin
        if (por_cnt == 4'd15) por_rst <= 1'b0;
        else por_cnt <= por_cnt + 4'd1;
    end
end

// ---------------------------------------------------------------- APF bridge commands
wire        reset_n;
wire [31:0] cmd_bridge_rd_data;
wire        ld_boot_done;
wire        status_boot_done  = ld_boot_done;
wire        status_setup_done = ld_boot_done;
wire        status_running    = reset_n;

wire        dataslot_requestread;      wire [15:0] dataslot_requestread_id;
wire        dataslot_requestwrite;     wire [15:0] dataslot_requestwrite_id;  wire [31:0] dataslot_requestwrite_size;
wire        dataslot_update;           wire [15:0] dataslot_update_id;        wire [31:0] dataslot_update_size;
wire        dataslot_allcomplete;
wire [31:0] rtc_epoch_seconds, rtc_date_bcd, rtc_time_bcd;  wire rtc_valid;
wire        savestate_start, savestate_load;
wire        savestate_start_ack, savestate_start_busy, savestate_start_ok, savestate_start_err;
wire        savestate_load_ack, savestate_load_busy, savestate_load_ok, savestate_load_err;
wire        osnotify_inmenu;
wire        target_dataslot_ack, target_dataslot_done;  wire [2:0] target_dataslot_err;
wire [31:0] target_buffer_param_struct, target_buffer_resp_struct;
wire  [9:0] datatable_addr;  wire datatable_wren;  wire [31:0] datatable_data, datatable_q;

core_bridge_cmd icb (
    .clk ( clk_74a ), .reset_n ( reset_n ),
    .bridge_endian_little ( bridge_endian_little ),
    .bridge_addr ( bridge_addr ), .bridge_rd ( bridge_rd ), .bridge_rd_data ( cmd_bridge_rd_data ),
    .bridge_wr ( bridge_wr ), .bridge_wr_data ( bridge_wr_data ),
    .status_boot_done ( status_boot_done ), .status_setup_done ( status_setup_done ), .status_running ( status_running ),
    .dataslot_requestread ( dataslot_requestread ), .dataslot_requestread_id ( dataslot_requestread_id ),
    .dataslot_requestread_ack ( 1'b1 ), .dataslot_requestread_ok ( 1'b1 ),
    .dataslot_requestwrite ( dataslot_requestwrite ), .dataslot_requestwrite_id ( dataslot_requestwrite_id ),
    .dataslot_requestwrite_size ( dataslot_requestwrite_size ),
    .dataslot_requestwrite_ack ( 1'b1 ), .dataslot_requestwrite_ok ( 1'b1 ),
    .dataslot_update ( dataslot_update ), .dataslot_update_id ( dataslot_update_id ), .dataslot_update_size ( dataslot_update_size ),
    .dataslot_allcomplete ( dataslot_allcomplete ),
    .rtc_epoch_seconds ( rtc_epoch_seconds ), .rtc_date_bcd ( rtc_date_bcd ), .rtc_time_bcd ( rtc_time_bcd ), .rtc_valid ( rtc_valid ),
    .savestate_supported ( 1'b0 ), .savestate_addr ( 32'd0 ), .savestate_size ( 32'd0 ), .savestate_maxloadsize ( 32'd0 ),
    .savestate_start ( savestate_start ), .savestate_start_ack ( savestate_start_ack ), .savestate_start_busy ( savestate_start_busy ),
    .savestate_start_ok ( savestate_start_ok ), .savestate_start_err ( savestate_start_err ),
    .savestate_load ( savestate_load ), .savestate_load_ack ( savestate_load_ack ), .savestate_load_busy ( savestate_load_busy ),
    .savestate_load_ok ( savestate_load_ok ), .savestate_load_err ( savestate_load_err ),
    .osnotify_inmenu ( osnotify_inmenu ),
    .target_dataslot_read ( 1'b0 ), .target_dataslot_write ( 1'b0 ),
    .target_dataslot_getfile ( 1'b0 ), .target_dataslot_openfile ( 1'b0 ),
    .target_dataslot_ack ( target_dataslot_ack ), .target_dataslot_done ( target_dataslot_done ), .target_dataslot_err ( target_dataslot_err ),
    .target_dataslot_id ( 16'd0 ), .target_dataslot_slotoffset ( 32'd0 ),
    .target_dataslot_bridgeaddr ( 32'd0 ), .target_dataslot_length ( 32'd0 ),
    .target_buffer_param_struct ( target_buffer_param_struct ), .target_buffer_resp_struct ( target_buffer_resp_struct ),
    .datatable_addr ( datatable_addr ), .datatable_wren ( datatable_wren ),
    .datatable_data ( datatable_data ), .datatable_q ( datatable_q )
);

// ---------------------------------------------------------------- interact settings (0x200000xx) & game config (0x10000000)
import yb_pkg::*;
reg [1:0] a_aspect=0,s_aspect=0,aspect=0;
reg [1:0] a_crt=0,s_crt=0,crt=0;
reg [0:0] a_service=0,s_service=0,service=0;
reg [1:0] a_sticks=1,s_sticks=1,sticks=1;
reg [1:0] a_curve=0,s_curve=0,curve=0;
reg [1:0] a_arange=0,s_arange=0,arange=0;
reg [0:0] a_center=1,s_center=1,center=1;
reg [0:0] a_gear=1,s_gear=1,gear=1;
reg [0:0] a_gun=1,s_gun=1,gun=1;
reg [3:0] a_speed1=6,s_speed1=6,speed1=6;
reg [3:0] a_speed2=6,s_speed2=6,speed2=6;
reg [0:0] a_crosshair=1,s_crosshair=1,crosshair=1;
reg [0:0] a_pmenu=1,s_pmenu=1,pmenu=1;
reg [0:0] a_dimmer=1,s_dimmer=1,dimmer=1;
reg [0:0] a_autosave=1,s_autosave=1,autosave=1;
reg [2:0] a_irqline=0,s_irqline=0,irqline=0;
reg [0:0] a_finish=1,s_finish=1,finish=1;
reg [1:0] a_markers=0,s_markers=0,markers=0;
reg [3:0] a_coin_a=15,s_coin_a=15,coin_a=15;
reg [3:0] a_coin_b=15,s_coin_b=15,coin_b=15;
reg [0:0] a_demo=0,s_demo=0,demo=0;
reg [1:0] a_energy=3,s_energy=3,energy=3;
reg [0:0] a_shield=1,s_shield=1,shield=1;
reg [1:0] a_difficulty=3,s_difficulty=3,difficulty=3;
reg [1:0] a_cab0=1,s_cab0=1,cab0=1;
reg [1:0] a_cab1=2,s_cab1=2,cab1=2;
reg [1:0] a_credits1=1,s_credits1=1,credits1=1;
reg [0:0] a_allowcont=1,s_allowcont=1,allowcont=1;
reg [1:0] a_cab2=1,s_cab2=1,cab2=1;
reg [1:0] a_credits2=1,s_credits2=1,credits2=1;
reg [1:0] a_rcprice=3,s_rcprice=3,rcprice=3;
reg [0:0] a_rcmul1=1,s_rcmul1=1,rcmul1=1;
reg [1:0] a_rcmul2=3,s_rcmul2=3,rcmul2=3;
reg [2:0] a_rcbonus=7,s_rcbonus=7,rcbonus=7;
reg [1:0] a_credits3=3,s_credits3=3,credits3=3;
reg [0:0] a_chute=0,s_chute=0,chute=0;
reg [0:0] a_cab3=0,s_cab3=0,cab3=0;
reg [1:0] a_credits4=1,s_credits4=1,credits4=1;
reg [1:0] a_cab4=1,s_cab4=1,cab4=1;
reg [31:0] menu_q=0;reg menu_hit=0,save_hit=0;
wire [31:0] save_q;
wire [23:0] raster_rgb;wire raster_hs,raster_vs,raster_de,raster_skip;
always @(posedge clk_74a) begin
 menu_hit<=bridge_addr[31:16]==16'h2000;save_hit<=bridge_addr[31:16]==16'h6000;
 if(bridge_wr && bridge_addr[31:8]==24'h200000) case(bridge_addr[7:0])
 8'h00: {a_crt,a_aspect}<=bridge_wr_data[3:0];
8'h08: if(bridge_wr_data[0:0]<=1) a_service<=bridge_wr_data[0:0];
8'h0c: if(bridge_wr_data[1:0]<=2) a_sticks<=bridge_wr_data[1:0];
8'h10: {a_arange,a_curve}<=bridge_wr_data[3:0];
8'h18: if(bridge_wr_data[0:0]<=1) a_center<=bridge_wr_data[0:0];
8'h1c: if(bridge_wr_data[0:0]<=1) a_gear<=bridge_wr_data[0:0];
8'h20: {a_crosshair,a_gun}<=bridge_wr_data[1:0];
8'h24: if(bridge_wr_data[3:0]<=9) a_speed1<=bridge_wr_data[3:0];
8'h28: if(bridge_wr_data[3:0]<=9) a_speed2<=bridge_wr_data[3:0];
8'h30: {a_dimmer,a_pmenu}<=bridge_wr_data[1:0];
8'h38: if(bridge_wr_data[0:0]<=1) a_autosave<=bridge_wr_data[0:0];
8'h3c: if(bridge_wr_data[2:0]<=7) a_irqline<=bridge_wr_data[2:0];
8'h40: {a_markers,a_finish}<=bridge_wr_data[2:0];
8'h48: if(bridge_wr_data[3:0]<=15) a_coin_a<=bridge_wr_data[3:0];
8'h4c: if(bridge_wr_data[3:0]<=15) a_coin_b<=bridge_wr_data[3:0];
8'h50: if(bridge_wr_data[0:0]<=1) a_demo<=bridge_wr_data[0:0];
8'h54: if(bridge_wr_data[1:0]<=3) a_energy<=bridge_wr_data[1:0];
8'h58: if(bridge_wr_data[0:0]<=1) a_shield<=bridge_wr_data[0:0];
8'h5c: if(bridge_wr_data[1:0]<=3) a_difficulty<=bridge_wr_data[1:0];
8'h60: if(bridge_wr_data[1:0]<=3) a_cab0<=bridge_wr_data[1:0];
8'h64: if(bridge_wr_data[1:0]<=3) a_cab1<=bridge_wr_data[1:0];
8'h68: if(bridge_wr_data[1:0]<=3) a_credits1<=bridge_wr_data[1:0];
8'h6c: if(bridge_wr_data[0:0]<=1) a_allowcont<=bridge_wr_data[0:0];
8'h70: if(bridge_wr_data[1:0]<=3) a_cab2<=bridge_wr_data[1:0];
8'h74: if(bridge_wr_data[1:0]<=3) a_credits2<=bridge_wr_data[1:0];
8'h78: if(bridge_wr_data[1:0]<=3) a_rcprice<=bridge_wr_data[1:0];
8'h7c: {a_rcmul2,a_rcmul1}<=bridge_wr_data[2:0];
8'h84: if(bridge_wr_data[2:0]<=7) a_rcbonus<=bridge_wr_data[2:0];
8'h88: if(bridge_wr_data[1:0]<=3) a_credits3<=bridge_wr_data[1:0];
8'h8c: {a_cab3,a_chute}<=bridge_wr_data[1:0];
8'h94: if(bridge_wr_data[1:0]<=3) a_credits4<=bridge_wr_data[1:0];
8'h98: if(bridge_wr_data[1:0]<=3) a_cab4<=bridge_wr_data[1:0];
 default:;
 endcase
 case(bridge_addr[7:0])
 8'h00: menu_q<={a_crt,a_aspect};
8'h08: menu_q<=a_service;
8'h0c: menu_q<=a_sticks;
8'h10: menu_q<={a_arange,a_curve};
8'h18: menu_q<=a_center;
8'h1c: menu_q<=a_gear;
8'h20: menu_q<={a_crosshair,a_gun};
8'h24: menu_q<=a_speed1;
8'h28: menu_q<=a_speed2;
8'h30: menu_q<={a_dimmer,a_pmenu};
8'h38: menu_q<=a_autosave;
8'h3c: menu_q<=a_irqline;
8'h40: menu_q<={a_markers,a_finish};
8'h48: menu_q<=a_coin_a;
8'h4c: menu_q<=a_coin_b;
8'h50: menu_q<=a_demo;
8'h54: menu_q<=a_energy;
8'h58: menu_q<=a_shield;
8'h5c: menu_q<=a_difficulty;
8'h60: menu_q<=a_cab0;
8'h64: menu_q<=a_cab1;
8'h68: menu_q<=a_credits1;
8'h6c: menu_q<=a_allowcont;
8'h70: menu_q<=a_cab2;
8'h74: menu_q<=a_credits2;
8'h78: menu_q<=a_rcprice;
8'h7c: menu_q<={a_rcmul2,a_rcmul1};
8'h84: menu_q<=a_rcbonus;
8'h88: menu_q<=a_credits3;
8'h8c: menu_q<={a_cab3,a_chute};
8'h94: menu_q<=a_credits4;
8'h98: menu_q<=a_cab4;
 default:menu_q<=0;
 endcase
 bridge_rd_data<=save_hit?save_q:menu_hit?menu_q:cmd_bridge_rd_data;
end
reg [31:0] joy1a,joy1,joy2a,joy2;
reg [15:0] p2a,p2;
always @(posedge clk_sys) begin
 joy1a<=cont1_joy==0 ? 32'h80808080:cont1_joy;joy1<=joy1a;joy2a<=cont2_joy==0 ? 32'h80808080:cont2_joy;joy2<=joy2a;p2a<=cont2_key[15:0];p2<=p2a;
 s_aspect<=a_aspect;aspect<=s_aspect;
s_crt<=a_crt;crt<=s_crt;
s_service<=a_service;service<=s_service;
s_sticks<=a_sticks;sticks<=s_sticks;
s_curve<=a_curve;curve<=s_curve;
s_arange<=a_arange;arange<=s_arange;
s_center<=a_center;center<=s_center;
s_gear<=a_gear;gear<=s_gear;
s_gun<=a_gun;gun<=s_gun;
s_speed1<=a_speed1;speed1<=s_speed1;
s_speed2<=a_speed2;speed2<=s_speed2;
s_crosshair<=a_crosshair;crosshair<=s_crosshair;
s_pmenu<=a_pmenu;pmenu<=s_pmenu;
s_dimmer<=a_dimmer;dimmer<=s_dimmer;
s_autosave<=a_autosave;autosave<=s_autosave;
s_irqline<=a_irqline;irqline<=s_irqline;
s_finish<=a_finish;finish<=s_finish;
s_markers<=a_markers;markers<=s_markers;
s_coin_a<=a_coin_a;coin_a<=s_coin_a;
s_coin_b<=a_coin_b;coin_b<=s_coin_b;
s_demo<=a_demo;demo<=s_demo;
s_energy<=a_energy;energy<=s_energy;
s_shield<=a_shield;shield<=s_shield;
s_difficulty<=a_difficulty;difficulty<=s_difficulty;
s_cab0<=a_cab0;cab0<=s_cab0;
s_cab1<=a_cab1;cab1<=s_cab1;
s_credits1<=a_credits1;credits1<=s_credits1;
s_allowcont<=a_allowcont;allowcont<=s_allowcont;
s_cab2<=a_cab2;cab2<=s_cab2;
s_credits2<=a_credits2;credits2<=s_credits2;
s_rcprice<=a_rcprice;rcprice<=s_rcprice;
s_rcmul1<=a_rcmul1;rcmul1<=s_rcmul1;
s_rcmul2<=a_rcmul2;rcmul2<=s_rcmul2;
s_rcbonus<=a_rcbonus;rcbonus<=s_rcbonus;
s_credits3<=a_credits3;credits3<=s_credits3;
s_chute<=a_chute;chute<=s_chute;
s_cab3<=a_cab3;cab3<=s_cab3;
s_credits4<=a_credits4;credits4<=s_credits4;
s_cab4<=a_cab4;cab4<=s_cab4;
end

wire clk_ram=clk_sd, pll_locked=pll_core_locked;
wire sdram_ready,rom_loaded,ioctl_download,ioctl_wr,ioctl_wait,ioctl_overflow,store_busy;
wire [15:0] ioctl_index,ioctl_dout;
wire [26:0] ioctl_addr;
reg [2:0] boot=0;
always @(posedge clk_74a) boot<={boot[1:0],sdram_ready};
assign ld_boot_done=boot[2];
reg [1:0] mem_sync=0;
always @(posedge clk_sys) mem_sync <= {mem_sync[0],sdram_ready};
wire sdram_ready_sys=mem_sync[1];
yb_cart_input cart_input(.*);
wire [7:0] r,g,b;
wire ce_pix,hs,vs,hb,vb;
wire signed [15:0] aud_l,aud_r;
reg [2:0] run=0,menu=0;
reg [15:0] pad0,pad;
always @(posedge clk_sys) begin run<={run[1:0],reset_n}; menu<={menu[1:0],osnotify_inmenu};pad0<=cont1_key[15:0];pad<=pad0; end
reg [7:0] game_id=0;
wire score_hit,score_write,starting,freeze,nv_load;
wire [15:0] score_read,score_addr,score_data,nv_q,nv_data;
wire [12:0] nv_addr;wire [1:0] score_be;
wire ready=!por_rst && run[2] && rom_loaded && !ioctl_overflow;
wire reset=!ready || starting;
wire pause=(menu[2] && pmenu)||freeze;
wire [7:0] coinage=game_id==3 ? {rcbonus,rcmul2,rcmul1,rcprice}:{coin_b,coin_a};
yb_scores saves(.clk(clk_sys),.clk_74a(clk_74a),.bridge_wr(bridge_wr),.bridge_addr(bridge_addr),.bridge_wr_data(bridge_wr_data),
 .save_q(save_q),.ready(ready),.enable(autosave),.id(game_id),.vb(vb),.nv_q(nv_q),.nv_addr(nv_addr),.nv_load(nv_load),.nv_data(nv_data),
 .starting(starting),.yaddr(score_addr),.ydat(score_data),.ybe(score_be),.ywrite(score_write),.yrdata(score_read),.selected(score_hit),.freeze(freeze));
wire [15:0] p2_btn={2'd0,p2[6],p2[8],p2[9],3'b0,p2[14],p2[15],p2[5],p2[4],p2[0],p2[1],p2[2],p2[3]};

wire [15:0] p1_btn={2'd0,pad[6],pad[8],pad[9],1'b0,pad[7]&pad[8],pad[7]&pad[9],pad[14],pad[15],pad[5],pad[4],pad[0],pad[1],pad[2],pad[3]};
wire DDRAM_BUSY,DDRAM_DOUT_READY,DDRAM_RD,DDRAM_WE;
wire [7:0] DDRAM_BURSTCNT,DDRAM_BE;
wire [28:0] DDRAM_ADDR;
wire [63:0] DDRAM_DOUT,DDRAM_DIN;
wire [5:0] ps_a;
wire [31:0] ps_dq_o;
wire        ps_dq_oe, ps_adv_n, ps_ce_n, ps_oe_n, ps_we_n, ps_cre, ps_clk_en;
wire  [1:0] ps_ub_n, ps_lb_n;

fs_psram fs
(
    .clk ( clk_ram ), .init ( ~pll_core_locked ),
    .ddr_busy ( DDRAM_BUSY ), .ddr_burstcnt ( DDRAM_BURSTCNT ), .ddr_addr ( DDRAM_ADDR ), .ddr_dout ( DDRAM_DOUT ),
    .ddr_dout_ready ( DDRAM_DOUT_READY ), .ddr_rd ( DDRAM_RD ), .ddr_din ( DDRAM_DIN ), .ddr_be ( DDRAM_BE ), .ddr_we ( DDRAM_WE ),
    .ps_a ( ps_a ), .ps_dq_o ( ps_dq_o ), .ps_dq_oe ( ps_dq_oe ), .ps_dq_i ( {cram1_dq, cram0_dq} ),
    .ps_adv_n ( ps_adv_n ), .ps_ce_n ( ps_ce_n ), .ps_oe_n ( ps_oe_n ), .ps_we_n ( ps_we_n ), .ps_cre ( ps_cre ),
    .ps_ub_n ( ps_ub_n ), .ps_lb_n ( ps_lb_n ), .ps_clk_en ( ps_clk_en )
);

altddio_out
#(
    .extend_oe_disable ( "OFF" ), .intended_device_family ( "Cyclone V" ), .invert_output ( "OFF" ),
    .lpm_hint ( "UNUSED" ), .lpm_type ( "altddio_out" ), .oe_reg ( "UNREGISTERED" ), .power_up_high ( "OFF" ),
    .width ( 2 )
)
cramclk_ddr
(
    .datain_h ( 2'b00 ), .datain_l ( {2{ps_clk_en}} ), .outclock ( clk_ram ), .dataout ( {cram1_clk, cram0_clk} ),
    .aclr ( 1'b0 ), .aset ( 1'b0 ), .oe ( 1'b1 ), .outclocken ( 1'b1 ), .sclr ( 1'b0 ), .sset ( 1'b0 )
);

assign cram0_a     = ps_a;                  assign cram1_a     = ps_a;
assign cram0_dq    = ps_dq_oe ? ps_dq_o[15:0]  : 16'hZZZZ;
assign cram1_dq    = ps_dq_oe ? ps_dq_o[31:16] : 16'hZZZZ;
assign cram0_adv_n = ps_adv_n;              assign cram1_adv_n = ps_adv_n;
assign cram0_cre   = ps_cre;                assign cram1_cre   = ps_cre;
assign cram0_ce0_n = ps_ce_n;               assign cram1_ce0_n = ps_ce_n;
assign cram0_ce1_n = 1'b1;                  assign cram1_ce1_n = 1'b1;
assign cram0_oe_n  = ps_oe_n;               assign cram1_oe_n  = ps_oe_n;
assign cram0_we_n  = ps_we_n;               assign cram1_we_n  = ps_we_n;
assign cram0_ub_n  = ps_ub_n[0];            assign cram1_ub_n  = ps_ub_n[1];
assign cram0_lb_n  = ps_lb_n[0];            assign cram1_lb_n  = ps_lb_n[1];

wire        sw_req, sw_ack;
wire [24:1] sw_addr;
wire [15:0] sw_din;
wire  [1:0] sw_be;
board_desc_t board_desc;

yb_rom_loader loader (
    .clk(clk_sys), .rst(~pll_locked),
    .mem_ready(sdram_ready_sys),
    .ioctl_download(ioctl_download), .ioctl_index(ioctl_index[7:0]),
    .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_wait(ioctl_wait),
    .board_desc(board_desc),
    .sdr_wr_req(sw_req), .sdr_wr_addr(sw_addr), .sdr_wr_din(sw_din),
    .sdr_wr_be(sw_be), .sdr_wr_ack(sw_ack),
    .rom_loaded(rom_loaded)
);

/////////////////////////////////   SDRAM   ///////////////////////////////////
wire        p0_req, p0_ack, p1_req, p1_ack, p2_req, p2_ack, p3_req, p3_ack;
wire        p4_req, p4_ack, p5_req, p5_ack, p6_req, p6_ack, p7_req, p7_ack, p3_urgent, p4_urgent;
wire [24:3] p0_addr, p1_addr, p3_addr, p5_addr;
wire [24:4] p2_addr, p4_addr, p7_addr;
wire [24:1] p6_addr;
wire [63:0] p0_dout, p1_dout, p3_dout, p5_dout;
wire[127:0] p2_dout, p4_dout, p7_dout;
wire [15:0] p6_dout;

sdram sdram (
    .clk(clk_ram), .init(~pll_locked), .ready(sdram_ready),
    .SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_BA(dram_ba),
    .SDRAM_DQML(dram_dqm[0]), .SDRAM_DQMH(dram_dqm[1]),
    .SDRAM_nCS(), .SDRAM_nCAS(dram_cas_n),
    .SDRAM_nRAS(dram_ras_n), .SDRAM_nWE(dram_we_n), .SDRAM_CKE(dram_cke),
    .wr_req(sw_req), .wr_addr(sw_addr), .wr_din(sw_din), .wr_be(sw_be), .wr_ack(sw_ack),
    .p0_req(p0_req), .p0_addr(p0_addr), .p0_dout(p0_dout), .p0_ack(p0_ack),
    .p1_req(p1_req), .p1_addr(p1_addr), .p1_dout(p1_dout), .p1_ack(p1_ack),
    .p2_req(p2_req), .p2_addr(p2_addr), .p2_dout(p2_dout), .p2_ack(p2_ack),
    .p3_req(p3_req), .p3_addr(p3_addr), .p3_dout(p3_dout), .p3_ack(p3_ack), .p3_urgent(p3_urgent),
    .p4_req(p4_req), .p4_addr(p4_addr), .p4_dout(p4_dout), .p4_ack(p4_ack), .p4_urgent(p4_urgent),
    .p5_req(p5_req), .p5_addr(p5_addr), .p5_dout(p5_dout), .p5_ack(p5_ack),
    .p6_req(p6_req), .p6_addr(p6_addr), .p6_dout(p6_dout), .p6_ack(p6_ack),
    .p7_req(p7_req), .p7_addr(p7_addr), .p7_dout(p7_dout), .p7_ack(p7_ack)
);
reg [7:0] dips;
always_comb begin dips=8'h7e; case(board_desc.game_id)
0:begin dips=8'h7e;dips[0:0]=demo;dips[2:1]=energy;dips[3:3]=shield;dips[5:4]=difficulty;dips[7:6]=cab0;end
1:begin dips=8'hea;dips[1:0]=cab1;dips[2:2]=demo;dips[4:3]=credits1;dips[5:5]=allowcont;dips[7:6]=difficulty;end
2:begin dips=8'h6b;dips[1:0]=difficulty;dips[2:2]=demo;dips[4:3]=cab2;dips[5:5]=allowcont;dips[7:6]=credits2;end
3:begin dips=8'h73;dips[1:0]=credits3;dips[2:2]=chute;dips[3:3]=cab3;dips[6:5]=difficulty;dips[7:7]=demo;end
4:begin dips=8'h5b;dips[1:0]=difficulty;dips[2:2]=demo;dips[3:3]=allowcont;dips[5:4]=credits4;dips[7:6]=cab4;end
default:;
endcase end
always @(posedge clk_sys) if(ioctl_download && ioctl_wr && ioctl_addr==0) game_id<=ioctl_dout[7:0];
yb_core core (
 .score_hit(score_hit),.score_write(score_write),.score_read(score_read),.score_addr(score_addr),.score_data(score_data),.score_be(score_be),
 .clk_sys(clk_sys),.clk_ram(clk_ram),.reset(reset),.pause(pause),.board_desc(board_desc),
 .sram_a(sram_a),.sram_dq(sram_dq),.sram_we_n(sram_we_n),.sram_oe_n(sram_oe_n),.sram_ub_n(sram_ub_n),.sram_lb_n(sram_lb_n),
    .DDRAM_BUSY(DDRAM_BUSY), .DDRAM_BURSTCNT(DDRAM_BURSTCNT), .DDRAM_ADDR(DDRAM_ADDR),
    .DDRAM_DOUT(DDRAM_DOUT), .DDRAM_DOUT_READY(DDRAM_DOUT_READY), .DDRAM_RD(DDRAM_RD),
    .DDRAM_DIN(DDRAM_DIN), .DDRAM_BE(DDRAM_BE), .DDRAM_WE(DDRAM_WE),
    .p0_req(p0_req), .p0_addr(p0_addr), .p0_dout(p0_dout), .p0_ack(p0_ack),
    .p1_req(p1_req), .p1_addr(p1_addr), .p1_dout(p1_dout), .p1_ack(p1_ack),
    .p2_req(p2_req), .p2_addr(p2_addr), .p2_dout(p2_dout), .p2_ack(p2_ack),
    .p3_req(p3_req), .p3_addr(p3_addr), .p3_dout(p3_dout), .p3_ack(p3_ack), .p3_urgent(p3_urgent),
    .p4_req(p4_req), .p4_addr(p4_addr), .p4_dout(p4_dout), .p4_ack(p4_ack), .p4_urgent(p4_urgent),
    .p5_req(p5_req), .p5_addr(p5_addr), .p5_dout(p5_dout), .p5_ack(p5_ack),
    .p6_req(p6_req), .p6_addr(p6_addr), .p6_dout(p6_dout), .p6_ack(p6_ack),
    .p7_req(p7_req), .p7_addr(p7_addr), .p7_dout(p7_dout), .p7_ack(p7_ack),
    .p1_buttons(p1_btn), .p2_buttons(p2_btn),
    .stick2_x(joy2[7:0]^8'h80),.stick2_y(joy2[15:8]^8'h80),.gun_mode(gun),.speed1(speed1),.speed2(speed2),.xhair_en(crosshair),
    .stick_x(joy1[7:0]^8'h80),.stick_y(joy1[15:8]^8'h80),.throttle(sticks==1 ? 8'h80 : joy1[31:24]),.stick_mode(sticks),
    .ana_curve(curve),.ana_range(arange),.stick_hold(!center),.shifter_en(gear),.dbg_irq2(irqline),.dbg_finish(finish),.dbg_marker(markers),
    .dsw_a(coinage),.dsw_b(dips),.service(p1_btn[9]),.test(service|p1_btn[8]),.coin1(p1_btn[7]),.coin2(p2_btn[7]),
    .nv_download(nv_load),.nv_upload(1'b0),.nv_wr(nv_load),.nv_rd(1'b1),.nv_addr(nv_addr),.nv_din(nv_data),.nv_dout(nv_q),
    .hs_addr('0),.hs_din('0),.hs_write('0),.hs_rd('0),.hs_wr('0),
    .r(r),.g(g),.b(b),.ce_vid(ce_pix),.hs(hs),.vs(vs),.hb(hb),.vb(vb),.audio_l(aud_l),.audio_r(aud_r));
reg [1:0] crt_v,crt_q;reg paused_v,paused_q,prev_de,odd;
reg [9:0] dim_count=0;
always @(posedge clk_vid) begin
 crt_q<=crt;crt_v<=crt_q;paused_q<=pmenu && menu[2] && dimmer; paused_v<=paused_q;
 prev_de<=raster_de;
 if(raster_vs) begin odd<=0;if(!paused_v) dim_count<=0;else if(dim_count<600) dim_count<=dim_count+1'b1;end
 else if(prev_de && !raster_de) odd<=~odd;
end
wire [1:0] shade=!raster_de?0:dim_count>=600?2:odd?crt_v:0;
function automatic [7:0] shade_chan(input [7:0] val,input [1:0] lvl);
 case(lvl)
  1:shade_chan=val-(val>>2);2:shade_chan=val>>1;3:shade_chan=val>>2;default:shade_chan=val;
 endcase
endfunction
wire [23:0] fx_rgb={shade_chan(raster_rgb[23:16],shade),shade_chan(raster_rgb[15:8],shade),shade_chan(raster_rgb[7:0],shade)};
video_out u_vout (
    .clk_sys ( clk_sys ), .clk_vid ( clk_vid ), .board_reset ( reset ),
    .vid_r ( r ), .vid_g ( g ), .vid_b ( b ),
    .vid_hs ( hs ), .vid_vs ( vs ), .vid_hb ( hb ), .vid_vb ( vb ),
    .video_rgb ( raster_rgb ), .video_de ( raster_de ), .video_hs ( raster_hs ), .video_vs ( raster_vs ),
    .video_skip ( raster_skip ),
    .scaler_slot ( {1'b0,aspect} )
);
yb_score_size score_size(.*);
always @(posedge clk_vid) begin
 video_rgb<=fx_rgb;
 video_hs<=raster_hs;
 video_vs<=raster_vs;
 video_de<=raster_de;
 video_skip<=raster_skip;
end

assign video_rgb_clock    = clk_vid;
assign video_rgb_clock_90 = clk_vid_90;

audio_out u_aout (
    .clk_sys ( clk_sys ), .clk_74a ( clk_74a ),
    .ym_l ( aud_l ), .ym_r ( aud_r ),
    .c140_l ( 16'd0 ), .c140_r ( 16'd0 ),
    .audio_mclk ( audio_mclk ), .audio_lrck ( audio_lrck ), .audio_dac ( audio_dac )
);

endmodule
`default_nettype wire

