import subprocess
import sys
import os

compile_cmd = "riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -c {0} -o {1}.o"
objcopy_cmd = "riscv64-unknown-elf-objcopy -O binary {0}.o {0}.bin"

def main(): 
    if len(sys.argv) < 3:
        print("Usage: python build.py <source.s> <out_folder>")
        sys.exit(1)

    program = sys.argv[1]        
    out_folder = sys.argv[2]     
    
    prog_name = os.path.splitext(os.path.basename(program))[0]
    base_path = f"{out_folder}/{prog_name}"

    os.makedirs(out_folder, exist_ok=True)

    subprocess.run(compile_cmd.format(program, base_path).split(), check=True)
    subprocess.run(objcopy_cmd.format(base_path).split(), check=True)

    with open(f"{base_path}.bin", "rb") as file:
        object_data = file.read()

    bank_count = 4
    total_bytes = len(object_data)

    for i in range(bank_count):
        with open(f"{out_folder}/bank{i}.hex", "w") as file:
            for j in range(i, total_bytes, bank_count):
                file.write(f"{object_data[j]:02X}\n")

    with open(f"{out_folder}/instructions.txt", "w") as inst_file:
        with open(program, "r") as file:
            contents = file.read()

        contents = "\n".join(filter(lambda x: len(x) > 0 and x[-1] != ':', contents.strip().split("\n")))
        inst_file.write(contents)


    print(f"success, processed {total_bytes} bytes into {bank_count} memory banks.")

if __name__ == "__main__":
    main()
