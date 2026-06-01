module mem (
    input  logic        clk,
    input  logic        write,
    input  logic [31:0] in_word,
    input  logic [31:0] addr,
    input  logic [ 3:0] mask,
    output logic [31:0] out_word
);
  logic [7:0] bank0[256];
  logic [7:0] bank1[256];
  logic [7:0] bank2[256];
  logic [7:0] bank3[256];

  logic [7:0] word_addr;

  assign word_addr = addr[9:2];  //addr[31:2]
  assign out_word  = {bank3[word_addr], bank2[word_addr], bank1[word_addr], bank0[word_addr]};

  always @(posedge clk) begin
    if (write) begin
      if (mask[0]) bank0[word_addr] <= in_word[7:0];
      if (mask[1]) bank1[word_addr] <= in_word[15:8];
      if (mask[2]) bank2[word_addr] <= in_word[23:16];
      if (mask[3]) bank3[word_addr] <= in_word[31:24];
    end
  end
endmodule







