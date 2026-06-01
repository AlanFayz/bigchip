VERILATOR = verilator
V_FLAGS   = --binary -Wall -Wno-DECLFILENAME -Wno-UNUSED -Wno-UNDRIVEN --top-module tb_control

SRC_DIR   = src
TB_DIR    = tb

SRC       = $(SRC_DIR)/decoder.v $(SRC_DIR)/data.v $(SRC_DIR)/regs.v $(SRC_DIR)/mem.v $(SRC_DIR)/control.v
TB        = $(TB_DIR)/tb_decoder.v $(TB_DIR)/tb_data.v $(TB_DIR)/tb_control.v
OBJ_EXE   = obj_dir/Vtb_control

.PHONY: compile 

compile: $(OBJ_EXE)

$(OBJ_EXE): $(SRC) $(TB)
	$(VERILATOR) $(V_FLAGS) $(SRC) $(TB)

clean:
	@rm -rf obj_dir
