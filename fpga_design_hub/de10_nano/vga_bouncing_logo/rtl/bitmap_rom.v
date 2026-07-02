`default_nettype none

module bitmap_rom (
    input wire [4:0] x,
    input wire [4:0] y,
    output wire pixel
);
  reg [19:0] row_data;

  always @(*) begin
    case(y)
      5'd0:  row_data = 20'b11111111111111111111;
      5'd1:  row_data = 20'b11111111010101010101;
      5'd2:  row_data = 20'b11111111101101010001;
      5'd3:  row_data = 20'b11111111101101010101;
      5'd4:  row_data = 20'b11111111101110110101;
      5'd5:  row_data = 20'b11111111111111111111;
      5'd6:  row_data = 20'b11101100010100011011;
      5'd7:  row_data = 20'b11010110010110110101;
      5'd8:  row_data = 20'b11010111010110110001;
      5'd9:  row_data = 20'b11101100010110110101;
      5'd10: row_data = 20'b11111111111111111111;
      5'd11: row_data = 20'b11100000011111111111;
      5'd12: row_data = 20'b11000000001111111111;
      5'd13: row_data = 20'b10000010000110000011;
      5'd14: row_data = 20'b10000110000110111011;
      5'd15: row_data = 20'b10001110000110101011;
      5'd16: row_data = 20'b10000110000110111011;
      5'd17: row_data = 20'b10000010000110000011;
      5'd18: row_data = 20'b11000000001111111111;
      5'd19: row_data = 20'b11100000011111111111;
      default: row_data = 20'b0;
    endcase
  end

  // x index ke hisaab se exact 1 bit nikalna
  assign pixel = row_data[x];

endmodule