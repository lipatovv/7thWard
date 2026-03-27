
//////////////////////////////////////////////

module alu (input  [31:0]  rd1,
           input  [31:0]  rd2,
           input  [1:0] op,
           output reg [31:0]  res,
           output reg ZF, AF);
   always @ (*) begin
       case (op)
           2'b00   :   res = rd1 + rd2;
           2'b01   :   res = rd1 - rd2;
           2'b10   :   res = rd1 & rd2;
           2'b11   :   res = rd1 >> rd2;                                                                 
           default :   res = 0;
       endcase 

       ZF = !res;
       AF = res[31];
   end
   
endmodule


module pc_reg ( input CLK , reset,
                    input [31:0] data,
                    output reg [31:0] Q);
   always @ ( posedge CLK ) begin
       if(reset)
           Q <= 32'b00000000000000000000000000000000;
       else
           Q <= data;
   end
endmodule

module mux( input [31:0] a,
           input [31:0] b,
           input select,
           output [31:0] out);
   assign out = select ? a : b;
endmodule

module add_four( input [31:0] data,
                output [31:0] out);
   assign out = data + 4;
endmodule

module add_imm( input [31:0] data1,
               input [31:0] data2,
               output [31:0] out);
   assign out = data1 + data2;
endmodule

module imm_dec( input [31:0] to_decode,
               input [2:0] how,
               output reg [31:0] res);

   always @ (*) begin
       case (how)
       3'b000  :   res = {{21{to_decode[31]}},to_decode[30:20]};                                                        // i
       3'b001  :   res = {{21{to_decode[31]}},to_decode[30:25],to_decode[11:8],to_decode[7]};                           // s
       3'b010  :   res = {{20{to_decode[31]}},to_decode[7],to_decode[30:25],to_decode[11:8], 1'b0};                     // b 
       3'b011  :   res = {to_decode[31:12],{12{1'b0}}};                                                                 // u
       3'b100  :   res = {{12{to_decode[31]}},to_decode[19:12],to_decode[20],to_decode[30:25],to_decode[24:21],1'b0};   // j
       default :   res = 0;
       endcase 
   end
endmodule

module log_f(  input [31:0] val,
               output reg [31:0] res);
   reg [7:0] exp;
   always @ (*) begin
   exp = val[30:23];
   res = exp - 127;
   end


endmodule

module reg_space (  input clk, rw, rst,
                   input  [4:0] a1, a2, a3, 
                   input [31:0] wd,
                   output [31:0] rd1, rd2);

   reg [31:0] regs[31:0];

   initial begin
      regs[0] = 32'b0;
   end
   
   assign rd1 = regs[a1]; // word aligned
   assign rd2 = regs[a2]; // word aligned

   always @ (posedge clk ) begin 
   
      if (rw)
         regs[a3] = wd;
      regs[0] = 32'b0;
   end

   
endmodule

module control_unit (   input [31:0] instruction,
                       output reg [2:0] imm_signal,
                       output reg [1:0] op,
                       output  reg [9:0] configuration);
   always @ (*) begin
       case (instruction[6:0])
       7'b0110011  :   begin
                       configuration = 10'b1000000000;
                       imm_signal = 3'b111; // none
                       case(instruction[31:25])
                       7'b0000000  :   begin
                                       case(instruction[14:12])
                                       3'b000  :   op = 2'b00;
                                       3'b111  :   op = 2'b10;
                                       3'b101  :   op = 2'b11;
                                       endcase 
                                       end
                       7'b0100000  :   op = 2'b01;
                       endcase 
                       end

       7'b0010011  :   begin /// addi
                       configuration = 10'b1010000000;
                       imm_signal = 3'b000; // i 
                       op = 2'b00;
                       end

       7'b1100011  :   begin /// blt, beq
                       imm_signal = 3'b010; // b 
                       op = 2'b01;
                       case(instruction[14:12])
                       3'b000  :   configuration = 10'b0001000000;
                       3'b100  :   configuration = 10'b0000100000;
                       endcase 
                       end
                   
       7'b0000011  :   begin /// lw
                       configuration = 10'b1010000100;
                       imm_signal = 3'b000; // i 
                       op = 2'b00;
                       end

       7'b0100011  :   begin /// st
                       configuration = 10'b0010001000;
                       imm_signal = 3'b001; // s 
                       op = 2'b00;
                       end                      
                       
       7'b0110111  :   begin /// lui
                       configuration = 10'b1100000000;
                       imm_signal = 3'b011; // u
                       op = 2'b00;
                       end

       7'b1101111  :   begin /// jal
                       configuration = 10'b1010000010;
                       imm_signal = 3'b100; // j
                       op = 2'b00;
                       end

       7'b1100111  :   begin /// jalr
                       configuration = 10'b1010010000;
                       imm_signal = 3'b000; // i
                       op = 2'b00;
                       end

       7'b0001011  :   begin /// log
                       configuration = 10'b1000000001;
                       imm_signal = 3'b000; // i
                       op = 2'b00;
                       end
       default :   configuration = 10'b0000000000;
       endcase 
   end
endmodule



`default_nettype none
module processor( input         clk, reset,
                 output [31:0] PC,
                 input  [31:0] instruction,
                 output        WE,
                 output [31:0] address_to_mem, 
                 output [31:0] data_to_mem,
                 input  [31:0] data_from_mem
               );


//config
   wire [9:0] configuration;
// signals
   wire reg_write, lui, alu_src, beq, blt, jalr, mem_to_reg, jal, log;
   wire [2:0] instr_type;
   wire [1:0] operation;
// flags    
   wire ZF, AF;
// wires
   wire [31:0] pc_in, next_instruction;
   wire [31:0] rd1, wd;
   wire [31:0] alu_second_in;
   wire [31:0] jal_mux_to_towdreg, to_wd_reg;
   wire [31:0] log_res, lui_res,imm_operand;
   wire [31:0] pc_plus_imm, to_reg;
                    
// sart
   
   control_unit make_config(instruction, instr_type, operation, {reg_write, lui, alu_src, beq, blt, jalr, WE, mem_to_reg, jal, log}); 

   pc_reg      pc_reg_m(clk, reset, pc_in, PC);
   add_four    pc_to_next_m(PC, next_instruction);
   reg_space   reg_space_m(clk, reg_write, reset ,instruction[19:15], instruction[24:20], instruction[11:7], wd, rd1, data_to_mem);
   log_f       log_m(rd1, log_res);
   imm_dec     imm_dec_m(instruction, instr_type, imm_operand);
   add_imm     add_imm_m(imm_operand, PC, pc_plus_imm);
   alu         alu_m(rd1, alu_second_in, operation, address_to_mem, ZF, AF);
   


               
// muxs
   mux mux1(to_reg, next_instruction, jal | jalr | ((blt & AF) | (beq & ZF)), pc_in);
   mux mux2(imm_operand, to_wd_reg, lui, lui_res);
   mux mux3(log_res, lui_res, log, wd);
   mux mux4(imm_operand, data_to_mem, alu_src, alu_second_in);
   mux mux5(address_to_mem, pc_plus_imm, jalr, to_reg);
   mux mux6(next_instruction, address_to_mem, jal | jalr, jal_mux_to_towdreg);
   mux mux7(data_from_mem, jal_mux_to_towdreg, mem_to_reg, to_wd_reg);

endmodule





//... add new modules here ...
`default_nettype wire