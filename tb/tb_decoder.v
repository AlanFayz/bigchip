module tb_decoder;
  logic [31:0] inst;
  logic [ 2:0] op_type;
  logic [ 1:0] op_class;
  logic [ 3:0] op;
  wire  [ 4:0] rs2;
  wire  [ 4:0] rs1;
  wire  [ 4:0] rsd;
  logic [11:0] imm12;
  logic [19:0] imm20;

  decoder uut (
      .inst(inst),
      .op_type(op_type),
      .op_class(op_class),
      .op(op),
      .rs2(rs2),
      .rs1(rs1),
      .rsd(rsd),
      .imm12(imm12),
      .imm20(imm20)
  );

  typedef struct {
    logic [31:0] raw_instruction;
    logic [2:0]  exp_type;
    logic [1:0]  exp_class;
    logic [3:0]  exp_op;
    logic [4:0]  exp_rs1;
    logic [4:0]  exp_rs2;
    logic [4:0]  exp_rsd;
    logic [11:0] exp_imm12;
    logic [19:0] exp_imm20;
    string       name;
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
    Checker#(3)::check(op_type, current_case.exp_type, "op_type", current_case.name, index);
    Checker#(2)::check(op_class, current_case.exp_class, "op_class", current_case.name, index);
    Checker#(4)::check(op, current_case.exp_op, "op", current_case.name, index);

    case (current_case.exp_type)
      TYPE_R: begin
        Checker#(5)::check(rs1, current_case.exp_rs1, "rs1", current_case.name, index);
        Checker#(5)::check(rs2, current_case.exp_rs2, "rs2", current_case.name, index);
        Checker#(5)::check(rsd, current_case.exp_rsd, "rsd", current_case.name, index);
      end
      TYPE_I: begin
        Checker#(5)::check(rs1, current_case.exp_rs1, "rs1", current_case.name, index);
        Checker#(5)::check(rsd, current_case.exp_rsd, "rsd", current_case.name, index);
        Checker#(12)::check(imm12, current_case.exp_imm12, "imm12", current_case.name, index);
      end
      TYPE_S: begin
        Checker#(5)::check(rs1, current_case.exp_rs1, "rs1", current_case.name, index);
        Checker#(5)::check(rs2, current_case.exp_rs2, "rs2", current_case.name, index);
        Checker#(12)::check(imm12, current_case.exp_imm12, "imm12", current_case.name, index);
      end
      TYPE_B: begin
        Checker#(5)::check(rs1, current_case.exp_rs1, "rs1", current_case.name, index);
        Checker#(5)::check(rs2, current_case.exp_rs2, "rs2", current_case.name, index);
        Checker#(12)::check(imm12, current_case.exp_imm12, "imm12", current_case.name, index);
      end
      TYPE_U: begin
        Checker#(5)::check(rsd, current_case.exp_rsd, "rsd", current_case.name, index);
        Checker#(20)::check(imm20, current_case.exp_imm20, "imm20", current_case.name, index);
      end
      TYPE_J: begin
        Checker#(5)::check(rsd, current_case.exp_rsd, "rsd", current_case.name, index);
        Checker#(20)::check(imm20, current_case.exp_imm20, "imm20", current_case.name, index);
      end
      default: begin
        $display("ERROR: Unknown instruction type field passed to verify_inst task");
        $finish;
      end
    endcase
  endtask

  initial begin
    file_handler = $fopen("tb/test_cases_decoder.txt", "r");

    if (file_handler == 0) begin
      $display("couldn't find test cases file");
      $finish;
    end

    while (!$feof(
        file_handler
    )) begin
      int r_inst, r_type, r_class, r_op, r_rs1, r_rs2, r_rsd, r_imm12, r_imm20;
      string r_name;

      if ($fscanf(
              file_handler,
              "%h %d %d %d %d %d %d %h %h %s\n",
              r_inst,
              r_type,
              r_class,
              r_op,
              r_rs1,
              r_rs2,
              r_rsd,
              r_imm12,
              r_imm20,
              r_name
          ) == 10) begin

        test_suite[total].raw_instruction = r_inst[31:0];
        test_suite[total].exp_type        = r_type[2:0];
        test_suite[total].exp_class       = r_class[1:0];
        test_suite[total].exp_op          = r_op[3:0];
        test_suite[total].exp_rs1         = r_rs1[4:0];
        test_suite[total].exp_rs2         = r_rs2[4:0];
        test_suite[total].exp_rsd         = r_rsd[4:0];
        test_suite[total].exp_imm12       = r_imm12[11:0];
        test_suite[total].exp_imm20       = r_imm20[19:0];
        test_suite[total].name            = r_name;

        total++;
      end
    end

    $fclose(file_handler);

    $display("===decoder test bench===");
    for (int i = 0; i < total; i++) begin
      inst = test_suite[i].raw_instruction;
      #1;
      verify_inst(test_suite[i], i);
      $display("test #%0d OK: %s", i, test_suite[i].name);
    end
    $display("===finish decoder test bench===");
    $finish;
  end
endmodule









