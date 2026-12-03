module status_to_vga (
    input logic [1:0] status,   // 0=ACIMA 1=NORMAL 2=ABAIXO
    output logic [0:9] matrix [0:45]
);

always_comb begin
    case(status)
        2'd0: begin
            matrix[0] = 10'b0111111111;
            matrix[1] = 10'b1111111111;
            matrix[2] = 10'b1100110000;
            matrix[3] = 10'b1100110000;
            matrix[4] = 10'b1111111111;
            matrix[5] = 10'b0111111111;
            matrix[6] = '0;
            matrix[7] = '0;
            matrix[8] = 10'b0111111110;
            matrix[9] = 10'b1111111111;
            matrix[10] = 10'b1100000011;
            matrix[11] = 10'b1100000011;
            matrix[12] = 10'b1100000011;
            matrix[13] = 10'b1100000011;
            matrix[14] = '0;
            matrix[15] = '0;
            matrix[16] = 10'b1100000011;
            matrix[17] = 10'b1100000011;
            matrix[18] = 10'b1111111111;
            matrix[19] = 10'b1111111111;
            matrix[20] = 10'b1100000011;
            matrix[21] = 10'b1100000011;
            matrix[22] = '0;
            matrix[23] = '0;
            matrix[24] = 10'b1111111111;
            matrix[25] = 10'b0111000000;
            matrix[26] = 10'b0001110000;
            matrix[27] = 10'b0001110000;
            matrix[28] = 10'b0111000000;
            matrix[29] = 10'b1111111111;
            matrix[30] = '0;
            matrix[31] = '0;
            matrix[32] = 10'b0111111111;
            matrix[33] = 10'b1111111111;
            matrix[34] = 10'b1100110000;
            matrix[35] = 10'b1100110000;
            matrix[36] = 10'b1111111111;
            matrix[37] = 10'b0111111111;
            matrix[38] = '0;
            matrix[39] = '0;
            matrix[40] = '0;
            matrix[41] = '0;
            matrix[42] = '0;
            matrix[43] = '0;
            matrix[44] = '0;
            matrix[45] = '0;
        end
        2'd1: begin
            matrix[0] = 10'b1111111111;
            matrix[1] = 10'b0111000000;
            matrix[2] = 10'b0011100000;
            matrix[3] = 10'b0000111000;
            matrix[4] = 10'b0000001110;
            matrix[5] = 10'b1111111111;
            matrix[6] = '0;
            matrix[7] = '0;
            matrix[8] = 10'b0111111110;
            matrix[9] = 10'b1111111111;
            matrix[10] = 10'b1100000011;
            matrix[11] = 10'b1100000011;
            matrix[12] = 10'b1111111111;
            matrix[13] = 10'b0111111110;
            matrix[14] = '0;
            matrix[15] = '0;
            matrix[16] = 10'b1111111111;
            matrix[17] = 10'b1111111111;
            matrix[18] = 10'b1100111100;
            matrix[19] = 10'b1100110110;
            matrix[20] = 10'b1111110011;
            matrix[21] = 10'b0111100001;
            matrix[22] = '0;
            matrix[23] = '0;
            matrix[24] = 10'b1111111111;
            matrix[25] = 10'b0111000000;
            matrix[26] = 10'b0001110000;
            matrix[27] = 10'b0001110000;
            matrix[28] = 10'b0111000000;
            matrix[29] = 10'b1111111111;
            matrix[30] = '0;
            matrix[31] = '0;
            matrix[32] = 10'b0111111111;
            matrix[33] = 10'b1111111111;
            matrix[34] = 10'b1100110000;
            matrix[35] = 10'b1100110000;
            matrix[36] = 10'b1111111111;
            matrix[37] = 10'b0111111111;
            matrix[38] = '0;
            matrix[39] = '0;
            matrix[40] = 10'b1111111111;
            matrix[41] = 10'b1111111111;
            matrix[42] = 10'b0000000011;
            matrix[43] = 10'b0000000011;
            matrix[44] = 10'b0000000011;
            matrix[45] = 10'b0000000011;
        end
        2'd2: begin
            matrix[0] = 10'b0111111111;
            matrix[1] = 10'b1111111111;
            matrix[2] = 10'b1100110000;
            matrix[3] = 10'b1100110000;
            matrix[4] = 10'b1111111111;
            matrix[5] = 10'b0111111111;
            matrix[6] = '0;
            matrix[7] = '0;
            matrix[8] = 10'b1111111111;
            matrix[9] = 10'b1111111111;
            matrix[10] = 10'b1100110011;
            matrix[11] = 10'b1100110011;
            matrix[12] = 10'b1111111111;
            matrix[13] = 10'b0111001110;
            matrix[14] = '0;
            matrix[15] = '0;
            matrix[16] = 10'b0111111111;
            matrix[17] = 10'b1111111111;
            matrix[18] = 10'b1100110000;
            matrix[19] = 10'b1100110000;
            matrix[20] = 10'b1111111111;
            matrix[21] = 10'b0111111111;
            matrix[22] = '0;
            matrix[23] = '0;
            matrix[24] = 10'b1100000011;
            matrix[25] = 10'b1100000011;
            matrix[26] = 10'b1111111111;
            matrix[27] = 10'b1111111111;
            matrix[28] = 10'b1100000011;
            matrix[29] = 10'b1100000011;
            matrix[30] = '0;
            matrix[31] = '0;
            matrix[32] = 10'b1100000011;
            matrix[33] = 10'b0111001110;
            matrix[34] = 10'b0001111000;
            matrix[35] = 10'b0001111000;
            matrix[36] = 10'b0111001110;
            matrix[37] = 10'b1100000011;
            matrix[38] = '0;
            matrix[39] = '0;
            matrix[40] = 10'b0111111110;
            matrix[41] = 10'b1111111111;
            matrix[42] = 10'b1100000011;
            matrix[43] = 10'b1100000011;
            matrix[44] = 10'b1111111111;
            matrix[45] = 10'b0111111110;
        end
        default: begin
            matrix = '{default:0};
        end
    endcase
end

endmodule