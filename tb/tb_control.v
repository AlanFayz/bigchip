module tb_control;
  logic clk;
  logic rst;

  control uut (
      .clk(clk),
      .rst(rst)
  );

  string program_dir;
  string instructions[1024];
  string line;
  int inst_fd;
  int inst_count = 0;

  initial begin
    if ($value$plusargs("DIR=%s", program_dir)) begin
      $display("[TB] Loading program from command-line specified directory: %s", program_dir);
    end else begin
      program_dir = "tb/add";
      $display("[TB] No directory specified. Falling back to default: %s", program_dir);
    end

    $readmemh({program_dir, "/bank0.hex"}, uut.insts.bank0);
    $readmemh({program_dir, "/bank1.hex"}, uut.insts.bank1);
    $readmemh({program_dir, "/bank2.hex"}, uut.insts.bank2);
    $readmemh({program_dir, "/bank3.hex"}, uut.insts.bank3);

    inst_fd = $fopen({program_dir, "/instructions.txt"}, "r");
    if (inst_fd == 0) begin
      $display("couldn't find instruction source");
      $finish;
    end

    while (!$feof(
        inst_fd
    )) begin
      $fgets(line, inst_fd);

      if (line[line.len()-1] == "\n") instructions[inst_count++] = line.substr(0, line.len() - 2);
      else instructions[inst_count++] = line;
    end

    $fclose(inst_fd);

    clk = 0;
    rst = 1;

    #20;

    @(negedge clk);
    rst = 0;
  end

  always @(posedge clk) begin
    if (!rst) begin
      if (uut.da.reg_write && uut.da.rsd != 5'd0) begin
        $display("[register write] pc=0x%h x%0d=0x%h | %s", uut.pc_reg, uut.rsd, uut.da.rd_data,
                 instructions[uut.pc_reg>>2]);
      end
      if (uut.da.mem_write) begin
        $display("[memory write] pc=0x%h mem[%0d]=0x%h | %s", uut.pc_reg, uut.da.mem_addr,
                 uut.da.mem_in_word, instructions[uut.pc_reg>>2]);
      end
      if (uut.ebreak_ecall) begin
        $display("[ebreak/ecall] pc=0x%h | %s", uut.pc_reg, instructions[uut.pc_reg>>2]);
        $finish;
      end
    end
  end

  always begin
    #5 clk = ~clk;
  end
endmodule
