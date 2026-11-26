module vga_temperature #(
    parameter int GRAPH_WIDTH = 200
)(
    input logic clock,
    input logic reset,
    input logic [11:0] temp_data,
    input logic [11:0] max_temp,
    input logic [11:0] min_temp,
    input logic [11:0] set_point,
    output logic [3:0] color_red,
    output logic [3:0] color_green,
    output logic [3:0] color_blue,
    output logic vga_hs,
    output logic vga_vs
);

    localparam int H_DISPLAY = 640;
    localparam int H_FP = 16;
    localparam int H_SYNC = 96;
    localparam int H_BP = 48;
    localparam int H_TOTAL = H_DISPLAY + H_FP + H_SYNC + H_BP;

    localparam int V_DISPLAY = 480;
    localparam int V_FP = 10;
    localparam int V_SYNC = 2;
    localparam int V_BP = 33;
    localparam int V_TOTAL = V_DISPLAY + V_FP + V_SYNC + V_BP;  // 525

    // Objeto
    localparam int SIZE = 10; 
    localparam int X1 = 8*(H_DISPLAY-SIZE)/9;
    localparam int Y1 = 8*(V_DISPLAY-SIZE)/9;

    localparam int X2 = 5*(H_DISPLAY-SIZE)/9;

    localparam int X3 = 3*(H_DISPLAY-SIZE)/9;

    localparam int X4 = (H_DISPLAY-SIZE)/9;

    localparam int YP = 8*(V_DISPLAY-SIZE)/9 + 8;

    // ==============================================================================
    //  GRÁFICO

    localparam int LOWER_LIMIT = 5*(V_DISPLAY-SIZE)/6 + 1;

    logic graph_clk;
    divisor_clock #(.DIVISOR(50_000_000), .DUTY_CYCLE(50) ) graph_clk_inst (     // 2 Hz
        .clk_in(clock),
        .clk_out(graph_clk)
    );


    logic [11:0] shift_reg [0:GRAPH_WIDTH-1];

    genvar i;
    generate
        for(i=0; i < GRAPH_WIDTH-2; i++) begin
            always_ff @(posedge graph_clk or posedge reset) begin
                if(reset) shift_reg[i+1] <= '0;
                else shift_reg[i+1] <= shift_reg[i];
            end
        end
    endgenerate

    // Same Shift Reg Logic for the first and last registers
    always_ff @(posedge graph_clk or posedge reset) begin
        if(reset) begin
            shift_reg[0] <= '0;
            shift_reg[GRAPH_WIDTH-1] <= '0;
        end
        else begin
            shift_reg[0] <= temp_data;
            shift_reg[GRAPH_WIDTH-1] <= shift_reg[GRAPH_WIDTH-2];
        end
    end

    logic [9:0] x_points [0:GRAPH_WIDTH-1];    
    logic [9:0] y_points [0:GRAPH_WIDTH-1];
    genvar j;
    generate
        for(j=0; j < GRAPH_WIDTH; j++) begin
            assign x_points[j] = 10'd620 - j*(600/GRAPH_WIDTH);
            assign y_points[j] = 10'd520 - ((shift_reg[j]) >> 1); // Cada pixel vertical é 0.125 graus celsius
        end
    endgenerate



    // ==============================================================================

    logic [1:0] div_cnt;
    logic pix_clk;

    divisor_clock #(.DIVISOR(4), .DUTY_CYCLE(25) ) pix_clk_inst (     // 25 MHz
        .clk_in(clock),
        .clk_out(pix_clk)
    );

    logic [9:0] h_count, v_count;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            h_count <= 10'd0;
            v_count <= 10'd0;
        end else if (pix_clk) begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 10'd0;
                if (v_count == V_TOTAL - 1) v_count <= 10'd0;
                else v_count <= v_count + 10'd1;
            end 
            else begin
                h_count <= h_count + 10'd1;
            end
        end
    end

    // h_sync
    logic vga_hs_comb;
    assign vga_hs_comb = ~((h_count >= H_DISPLAY + H_FP) && (h_count <  H_DISPLAY + H_FP + H_SYNC));

    // v_sync
    logic vga_vs_comb;
    assign vga_vs_comb = ~((v_count >= V_DISPLAY + V_FP) && (v_count <  V_DISPLAY + V_FP + V_SYNC));

    
    // posicao objeto
    //logic [9:0] X1, Y1;
    logic frame_tick;

    assign frame_tick = pix_clk && (h_count == 10'd0) && (v_count == V_DISPLAY);

    // =================================================
    logic [3:0] temperatura_dezena;
    logic [3:0] temperatura_unidade;
    logic [3:0] temperatura_decimo;
    logic [3:0] temperatura_centesimo;
    temp_to_digits digit_temp1 (
        .temp(temp_data),
        .dezena(temperatura_dezena),
        .unidade(temperatura_unidade),
        .decimo(temperatura_decimo),
        .centesimo(temperatura_centesimo)
    );
    
    logic [3:0] max_dezena;
    logic [3:0] max_unidade;
    logic [3:0] max_decimo;
    logic [3:0] max_centesimo;
    temp_to_digits digit_temp2 (
        .temp(max_temp),
        .dezena(max_dezena),
        .unidade(max_unidade),
        .decimo(max_decimo),
        .centesimo(max_centesimo)
    );
    
    logic [3:0] min_dezena;
    logic [3:0] min_unidade;
    logic [3:0] min_decimo;
    logic [3:0] min_centesimo;
    temp_to_digits digit_temp3 (
        .temp(min_temp),
        .dezena(min_dezena),
        .unidade(min_unidade),
        .decimo(min_decimo),
        .centesimo(min_centesimo)
    );
    // ===================================================

    logic [11:0] upper_hyst;
    assign upper_hyst = set_point + 12'b000000010000;
    logic [11:0] lower_hyst;
    assign lower_hyst = set_point - 12'b000000010000;

    logic [9:0] y_upper_hyst;
    logic [9:0] y_lower_hyst;
    assign y_upper_hyst = 10'd520 - (upper_hyst >> 1);
    assign y_lower_hyst = 10'd520 - (lower_hyst >> 1);

    logic in_hyst_lines;
    assign in_hyst_lines = (v_count == y_upper_hyst) || (v_count == y_lower_hyst);

    // ===================================================
    logic [0:9][0:9] matrix_temperatura1;
    bin_to_vga bin_to_vga_inst1 (
        .number(temperatura_dezena),
        .matrix(matrix_temperatura1)
    );

    logic [0:9][0:9] matrix_temperatura2;
    bin_to_vga bin_to_vga_inst2 (
        .number(temperatura_unidade),
        .matrix(matrix_temperatura2)
    );

    logic [0:9][0:9] matrix_temperatura3;
    bin_to_vga bin_to_vga_inst3 (
        .number(temperatura_decimo),
        .matrix(matrix_temperatura3)
    );

    logic [0:9][0:9] matrix_temperatura4;
    bin_to_vga bin_to_vga_inst4 (
        .number(temperatura_centesimo),
        .matrix(matrix_temperatura4)
    );

    logic [0:9][0:9] matrix_max1;
    bin_to_vga bin_to_vga_max1 (
        .number(max_dezena),
        .matrix(matrix_max1)
    );

    logic [0:9][0:9] matrix_max2;
    bin_to_vga bin_to_vga_max2 (
        .number(max_unidade),
        .matrix(matrix_max2)
    );

    logic [0:9][0:9] matrix_max3;
    bin_to_vga bin_to_vga_max3 (
        .number(max_decimo),
        .matrix(matrix_max3)
    );

    logic [0:9][0:9] matrix_max4;
    bin_to_vga bin_to_vga_max4 (
        .number(max_centesimo),
        .matrix(matrix_max4)
    );

    logic [0:9][0:9] matrix_min1;
    bin_to_vga bin_to_vga_min1 (
        .number(min_dezena),
        .matrix(matrix_min1)
    );

    logic [0:9][0:9] matrix_min2;
    bin_to_vga bin_to_vga_min2 (
        .number(min_unidade),
        .matrix(matrix_min2)
    );

    logic [0:9][0:9] matrix_min3;
    bin_to_vga bin_to_vga_min3 (
        .number(min_decimo),
        .matrix(matrix_min3)
    );

    logic [0:9][0:9] matrix_min4;
    bin_to_vga bin_to_vga_min4 (
        .number(min_centesimo),
        .matrix(matrix_min4)
    );


    logic [GRAPH_WIDTH-1:0] in_graph;
    genvar k;
    generate
        for(k=0; k < GRAPH_WIDTH; k++) begin
            assign in_graph[k] = (h_count >= x_points[k]) && (v_count >= y_points[k])
                                && (h_count <= x_points[k]+1'b1) && (v_count <= y_points[k]+1'b1);
        end
    endgenerate

    logic in_object;
    always_comb begin
        // TEMPERATURA ATUAL 
        if ((h_count >= X1 + 19) && (h_count < X1 + 21) && // ponto
            (v_count >= YP) && (v_count < YP + 2)) begin

            in_object = 1'b1;
        end
        else if ((h_count >= X1) && (h_count < X1 + 10) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_temperatura1[h_count-X1][v_count-Y1];
        end
        else if ((h_count >= X1 + 9) && (h_count < X1 + 19) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_temperatura2[h_count-(X1+9)][v_count-Y1];
        end
        else if ((h_count >= X1 + 20) && (h_count < X1 + 30) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_temperatura3[h_count-(X1+20)][v_count-Y1];
        end
        else if ((h_count >= X1 + 29) && (h_count < X1 + 39) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_temperatura4[h_count-(X1+29)][v_count-Y1];
        end
        

        // TEMPERATURA MINIMA
        else if ((h_count >= X2 + 19) && (h_count < X2 + 21) && // ponto
            (v_count >= YP) && (v_count < YP + 2)) begin

            in_object = 1'b1;
        end
        else if ((h_count >= X2) && (h_count < X2 + 10) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min1[h_count-X2][v_count-Y1];
        end
        else if ((h_count >= X2 + 9) && (h_count < X2 + 19) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min2[h_count-(X2+9)][v_count-Y1];
        end
        else if ((h_count >= X2 + 20) && (h_count < X2 + 30) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min3[h_count-(X2+20)][v_count-Y1];
        end
        else if ((h_count >= X2 + 29) && (h_count < X2 + 39) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min4[h_count-(X2+29)][v_count-Y1];
        end
        

        // TEMPERATURA MAXIMA
        else if ((h_count >= X3 + 19) && (h_count < X3 + 21) && // ponto
            (v_count >= YP) && (v_count < YP + 2)) begin

            in_object = 1'b1;
        end
        else if ((h_count >= X3) && (h_count < X3 + 10) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_max1[h_count-X3][v_count-Y1];
        end
        else if ((h_count >= X3 + 9) && (h_count < X3 + 19) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_max2[h_count-(X3+9)][v_count-Y1];
        end
        else if ((h_count >= X3 + 20) && (h_count < X3 + 30) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_max3[h_count-(X3+20)][v_count-Y1];
        end
        else if ((h_count >= X3 + 29) && (h_count < X3 + 39) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_max4[h_count-(X3+29)][v_count-Y1];
        end
        
        else in_object = |in_graph;
    end

    logic in_footnote;
    assign in_footnote = (v_count >= LOWER_LIMIT);
    
    // always_ff @(posedge clock or posedge reset) begin
    //     if (reset) begin
    //         X1 <= X1[9:0];
    //         Y1 <= Y1[9:0];
    //     end else if (frame_tick) begin
    //         if (left_qq) begin
    //             if (X1 >= 1) X1 <= X1 - 10'd1;
    //             else X1 <= 10'd0;
    //         end 
    //         else if (right_qq) begin
    //             if (X1 + SIZE <= H_DISPLAY - 1) X1 <= X1 + 10'd1;
    //             else X1 <= H_DISPLAY[9:0] - SIZE[9:0];
    //         end

    //         if (up_qq) begin
    //             if (Y1 >= 1) Y1 <= Y1 - 10'd1;
    //             else Y1 <= 10'd0;
    //         end else if (down_qq) begin
    //             if (Y1 + SIZE <= V_DISPLAY - 1) Y1 <= Y1 + 10'd1;
    //             else Y1 <= V_DISPLAY[9:0] - SIZE[9:0];
    //         end
    //     end
    // end

    // Cor
    

    logic display_time;
    assign display_time = (h_count < H_DISPLAY) && (v_count < V_DISPLAY);

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            color_red   <= 4'h0;
            color_green <= 4'h0;
            color_blue  <= 4'h0;
            vga_hs      <= 1'b1;
            vga_vs      <= 1'b1;
        end else begin
            vga_hs <= vga_hs_comb;
            vga_vs <= vga_vs_comb;

            if (!display_time) begin
                color_red   <= 4'h0;
                color_green <= 4'h0;
                color_blue  <= 4'h0;
            end else if (in_object) begin       // objeto: branco
                color_red   <= 4'h2;
                color_green <= 4'h2;
                color_blue  <= 4'h2;
            end else if (in_hyst_lines) begin
                color_red   <= 4'hE;
                color_green <= 4'h6;
                color_blue  <= 4'hA;
            end else if (in_footnote) begin
                color_red   <= 4'h6;
                color_green <= 4'hC;
                color_blue  <= 4'hE; 
            end else begin                      // fundo: azul escuro
                color_red   <= 4'hD;
                color_green <= 4'hD;
                color_blue  <= 4'hD;
            end
        end
    end

endmodule