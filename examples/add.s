addi x5, x0, 5      
addi x6, x0, 0      

loop:
add x6, x6, x5      
addi x5, x5, -1     
bne x5, x0, loop    
sb x6, 20(x0)

ebreak              
