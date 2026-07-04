module fpga_top_vga(

      ///////// FPGA /////////
      input              FPGA_CLK1_50,
      input              FPGA_CLK2_50,
      input              FPGA_CLK3_50,

      ///////// GPIO /////////
	 //nut nhan va switch tren remotelab
	  inout       [35:0] GPIO_0,  
      inout       [35:0] GPIO_1,

      ///////// HDMI /////////
      inout              HDMI_I2C_SCL,
      inout              HDMI_I2C_SDA,
      // inout              HDMI_I2S,
      // inout              HDMI_LRCLK,
      inout              HDMI_MCLK,
      // inout              HDMI_SCLK,
      output             HDMI_TX_CLK,
      output      [23:0] HDMI_TX_D,
      output             HDMI_TX_DE,
      output             HDMI_TX_HS,
      input              HDMI_TX_INT,
      output             HDMI_TX_VS,

      ///////// KEY /////////
      // input       [1:0]  KEY,

      ///////// LED /////////
      output      [7:0]  LED

      ///////// SW /////////
      // input       [3:0]  SW
);



//=======================================================
//  REG/WIRE declarations
//=======================================================
wire				reset_n;
wire				clk_vga;

// VGA ASIC
wire [7:0] ui_in;    // Dedicated inputs
wire [7:0] uo_out;   // Dedicated outputs
wire [7:0] uio_in;   // IOs: Input path
wire [7:0] uio_out;  // IOs: Output path
wire [7:0] uio_oe;   // IOs: Enable path (active high: 0=input, 1=output)

//=======================================================
//  Structural coding
//=======================================================
///////////remote lab assignment////////////
// Khai bao bien noi (wire) de thay the cho nut bam/cong tac
wire [1:0] KEY;
wire [3:0] SW;
// Remote Lab dieu khien
assign KEY[0] = GPIO_0[0]; 
assign KEY[1] = GPIO_0[1];
assign SW[0] = GPIO_0[2]; 
assign SW[1] = GPIO_0[3]; 
assign SW[2] = GPIO_0[4]; 
assign SW[3] = GPIO_0[5]; 
	
// HDMI

assign HDMI_TX_D[23:16] = {uo_out[0], uo_out[4], {6{uo_out[0] | uo_out[4]}}}; // Red 
assign HDMI_TX_D[15:8]  = {uo_out[1], uo_out[5], {6{uo_out[1] | uo_out[5]}}}; // Green 
assign HDMI_TX_D[7:0]   = {uo_out[2], uo_out[6], {6{uo_out[2] | uo_out[6]}}}; // Blue 
assign HDMI_TX_HS = uo_out[7];
assign HDMI_TX_VS = uo_out[3];
assign HDMI_TX_CLK = ~clk_vga; //phase shift

// Control Switch
	// dung SW[0] de reset SW[1] va SW[2] de dieu khien
assign ui_in[1] = SW[1]; 
assign ui_in[0] = SW[2];

//clock for vga
//pll_25 u_pll_25 (
//	.refclk(FPGA_CLK1_50),
//   .rst(!SW[0]), //turn SW to 0 to reset
//	.outclk_0(clk_vga),		// 25.175 Mhz 
//	.locked(reset_n) 
// );

pll_49 u_pll_49 (
	.refclk(FPGA_CLK1_50),
   .rst(!SW[0]), //turn SW to 0 to reset
	.outclk_0(clk_vga),		// 49 Mhz 
	.locked(reset_n) 
 );
//vga asic module
top_vga u_top_vga (
    .ui_in(ui_in),    // Dedicated inputs
    .uo_out(uo_out),   // Dedicated outputs
    .uio_in(uio_in),   // IOs: Input path
    .uio_out(uio_out),  // IOs: Output path
    .uio_oe(uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
    .ena(1'b1),      // always 1 when the design is powered
    .clk(clk_vga),      // clock
	 .hdmi_tx_de(HDMI_TX_DE),
    .rst_n(reset_n)     // reset_n - low to reset
);
//HDMI I2C
I2C_HDMI_Config u_I2C_HDMI_Config (
	.iCLK(FPGA_CLK1_50),
	.iRST_N(reset_n),
	.I2C_SCLK(HDMI_I2C_SCL),
	.I2C_SDAT(HDMI_I2C_SDA),
	.HDMI_TX_INT(HDMI_TX_INT)
	 );


endmodule
