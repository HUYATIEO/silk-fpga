`default_nettype none
`define COLOR_CYAN 3'd5
`define FPGA_DEBUG
module top_vga (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered
    input  wire       clk,      // clock
`ifdef FPGA_DEBUG
	 output wire       hdmi_tx_de, // for fpga debug only 
`endif /* FPGA_DEBUG */
    input  wire       rst_n    // reset_n - low to reset

  );

  parameter LOGO_SIZE = 160;  // Size of the logo in pixels
//  parameter DISPLAY_WIDTH = 640;  // VGA display width
//  parameter DISPLAY_HEIGHT = 480;  // VGA display height
  parameter DISPLAY_WIDTH = 1024;
  parameter DISPLAY_HEIGHT = 600;
  // VGA signals
  wire hsync;
  wire vsync;
  reg [1:0] R;
  reg [1:0] G;
  reg [1:0] B;
  wire video_active;
  wire [10:0] pix_x;
  wire [9:0] pix_y;

  // Configuration
  wire cfg_tile = ui_in[0];
  wire cfg_color = ui_in[1];
  
  // fpga debug
  `ifdef FPGA_DEBUG
  assign hdmi_tx_de = video_active;
  `endif /* FPGA_DEBUG */
  
  // VGA PMOD 
  assign uo_out  = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

  // Unused outputs assigned to 0.
  assign uio_out = 0;
  assign uio_oe  = 0;

  // Suppress unused signals warning
  wire _unused_ok = &{ena, ui_in[7:1], uio_in};

  reg [9:0] prev_y;

  hvsync_generator vga_sync_gen (
                     .clk(clk),
                     .reset(~rst_n),
                     .hsync(hsync),
                     .vsync(vsync),
                     .display_on(video_active),
                     .hpos(pix_x),
                     .vpos(pix_y)
                   );

  reg [10:0] logo_left;
  reg [9:0] logo_top;
  reg dir_x;
  reg dir_y;

  wire pixel_value;
  reg [2:0] color_index;
  wire [5:0] color;

  wire [10:0] x = pix_x - logo_left;
  wire [9:0] y = pix_y - logo_top;

  // Thủ thuật RTL: Nếu pix_x < logo_left, x sẽ bị underflow thành số rất lớn (quanh 1023).
  // Do đó, chỉ cần kiểm tra x < LOGO_SIZE là đủ bao trọn điều kiện bounding box mà không cần x >= 0.
  wire logo_pixels = cfg_tile || (x < LOGO_SIZE && y < LOGO_SIZE);

  // Instantiation ROM
  bitmap_rom rom1 (
               // Phóng to x8 bằng cách bỏ đi 3 bit LSB.
               // 5 bit [7:3] sẽ quét giá trị từ 0 đến 19 (đủ 20 pixel) khi x chạy từ 0 đến 159.
               /* verilator lint_off WIDTH */
               .x(x[7:3]),
               .y(y[7:3]),
               .pixel(pixel_value)

             );

  palette palette_inst (
            .color_index(cfg_color ? color_index : `COLOR_CYAN),
            .rrggbb(color)
          );

  // RGB output logic
  always @(posedge clk)
  begin
    if (~rst_n)
    begin
      R <= 0;
      G <= 0;
      B <= 0;
    end
    else
    begin
      R <= 0;
      G <= 0;
      B <= 0;
      if (video_active && logo_pixels)
      begin
        R <= pixel_value ? color[5:4] : 0;
        G <= pixel_value ? color[3:2] : 0;
        B <= pixel_value ? color[1:0] : 0;
      end
    end
  end

  // Bouncing logic
  always @(posedge clk)
  begin
    if (~rst_n)
    begin
      logo_left <= 200;
      logo_top <= 200;
      dir_y <= 0;
      dir_x <= 1;
      color_index <= 0;
      prev_y <= 0;
    end
    else
    begin
      prev_y <= pix_y;
      if (pix_y == 0 && prev_y != pix_y)
      begin
        logo_left <= logo_left + (dir_x ? 1 : -1);
        logo_top  <= logo_top + (dir_y ? 1 : -1);
        if (logo_left - 1 == 0 && !dir_x)
        begin
          dir_x <= 1;
          color_index <= color_index + 1;
        end
        if (logo_left + 1 == DISPLAY_WIDTH - LOGO_SIZE && dir_x)
        begin
          dir_x <= 0;
          color_index <= color_index + 1;
        end
        if (logo_top - 1 == 0 && !dir_y)
        begin
          dir_y <= 1;
          color_index <= color_index + 1;
        end
        if (logo_top + 1 == DISPLAY_HEIGHT - LOGO_SIZE && dir_y)
        begin
          dir_y <= 0;
          color_index <= color_index + 1;
        end
      end
    end
  end

endmodule
