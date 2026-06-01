module tb_data;
  logic        clk;
  logic        rst;
  logic [ 4:0] rs1;
  logic [ 4:0] rs2;
  logic [ 4:0] rsd;
  logic [ 2:0] op_type;
  logic [ 1:0] op_class;
  logic [ 3:0] op;
  logic [11:0] imm12;
  logic [19:0] imm20;

  logic [31:0] pc_reg;
  logic [31:0] out_pc;
  logic        ebreak_ecall;

  data uut (
      .clk(clk),
      .rs1(rs1),
      .rs2(rs2),
      .rsd(rsd),
      .op_type(op_type),
      .op_class(op_class),
      .op(op),
      .imm12(imm12),
      .imm20(imm20),
      .in_pc(pc_reg),
      .out_pc(out_pc),
      .ebreak_ecall(ebreak_ecall)
  );

  typedef struct {
    logic [2:0] op_type;
    logic [1:0] op_class;
    logic [3:0] op;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rsd;
    logic [11:0] imm12;
    logic [19:0] imm20;
    logic [31:0] exp_pc;
    int reg_check;
    logic [31:0] exp_reg_value;
    int memory_check;
    logic [31:0] exp_mem_value;
    string name;
  } test_case_t;

  test_case_t test_suite[59];
  int total = 0;
  int file_handler;

  class Checker #(
      int WIDTH = 32
  );
    static task check(input logic [WIDTH-1:0] actual, input logic [WIDTH-1:0] expected,
                      input string var_name, input string test_name, input int index);
      if (actual != expected) begin
        $display("ERROR: [Test #%0d - %s] Match failed for output: %s", index, test_name, var_name);
        $display("Expected: %d (0b%b)", expected, expected);
        $display("Actual:   %d (0b%b)", actual, actual);
        $finish;
      end
    endtask
  endclass

  task verify_inst(input test_case_t current_case, input int index);
    Checker#(32)::check(pc_reg, current_case.exp_pc, "out_pc", current_case.name, index);

    if (current_case.reg_check >= 0) begin
      Checker#(32)::check(uut.r.registers[current_case.reg_check], current_case.exp_reg_value,
                          "register_value", current_case.name, index);
    end

    if (current_case.memory_check >= 0) begin
      int word_idx;
      logic [31:0] full_mem_word;

      word_idx = current_case.memory_check >> 2;
      full_mem_word = {
        uut.m.bank3[word_idx], uut.m.bank2[word_idx], uut.m.bank1[word_idx], uut.m.bank0[word_idx]
      };

      Checker#(32)::check(full_mem_word, current_case.exp_mem_value, "memory_word_value",
                          current_case.name, index);
    end
  endtask

  initial begin
    clk = 0;
    rst = 1;

    file_handler = $fopen("tb/test_cases_data.txt", "r");

    if (file_handler == 0) begin
      $display("couldn't find test cases file");
      $finish;
    end

    while (!$feof(
        file_handler
    )) begin
      int
          r_type,
          r_class,
          r_op,
          r_rs1,
          r_rs2,
          r_rsd,
          r_imm12,
          r_imm20,
          r_exp_pc,
          r_reg_check,
          r_exp_reg_value,
          r_memory_check,
          r_exp_mem_value;

      string r_name;

      if ($fscanf(
              file_handler,
              "%d %d %d %d %d %d %h %h %h %d %h %d %h %s\n",
              r_type,
              r_class,
              r_op,
              r_rs1,
              r_rs2,
              r_rsd,
              r_imm12,
              r_imm20,
              r_exp_pc,
              r_reg_check,
              r_exp_reg_value,
              r_memory_check,
              r_exp_mem_value,
              r_name
          ) == 14) begin
        test_suite[total].op_type       = r_type[2:0];
        test_suite[total].op_class      = r_class[1:0];
        test_suite[total].op            = r_op[3:0];
        test_suite[total].rs1           = r_rs1[4:0];
        test_suite[total].rs2           = r_rs2[4:0];
        test_suite[total].rsd           = r_rsd[4:0];
        test_suite[total].imm12         = r_imm12[11:0];
        test_suite[total].imm20         = r_imm20[19:0];
        test_suite[total].exp_pc        = r_exp_pc[31:0];
        test_suite[total].reg_check     = r_reg_check;
        test_suite[total].exp_reg_value = r_exp_reg_value[31:0];
        test_suite[total].memory_check  = r_memory_check;
        test_suite[total].exp_mem_value = r_exp_mem_value[31:0];
        test_suite[total].name          = r_name;
        total++;
      end
    end

    $fclose(file_handler);

    #10 rst = 0;

    $display("===data test bench===");
    for (int i = 0; i < total; i++) begin
      rsd      = test_suite[i].rsd;
      rs1      = test_suite[i].rs1;
      rs2      = test_suite[i].rs2;
      imm12    = test_suite[i].imm12;
      imm20    = test_suite[i].imm20;
      op_type  = test_suite[i].op_type;
      op_class = test_suite[i].op_class;
      op       = test_suite[i].op;

      @(posedge clk);
      @(negedge clk);

      verify_inst(test_suite[i], i);
      $display("test #%0d OK: %s", i, test_suite[i].name);
    end
    $display("===finish data test bench===");
    $finish;
  end

  always @(posedge clk) begin
    if (rst) pc_reg <= 32'd0;
    else pc_reg <= out_pc;
  end

  always begin
    #5 clk = ~clk;
  end
endmodule
