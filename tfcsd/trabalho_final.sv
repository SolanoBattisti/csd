module trabalho_final (
    input logic clock,
    input logic reset,

    input logic ps2_clk,
    input logic ps2_data,

    inout wire sda,
    output logic scl,
    output logic sensor_good,

    output logic tx_data,
    output logic tx_done,

    output logic [6:0] display,
    output logic [7:0] display_en,

    output logic [3:0] color_red,
    output logic [3:0] color_green,
    output logic [3:0] color_blue,
    output logic vga_hs,
    output logic vga_vs
);
    localparam int NUM_DISPLAYS = 8;

    logic [11:0] temp_data;
    sensor_temperatura sensor_inst (        // Instanciando o sensor de temperatura através do ADT7420
        .clock(clock),
        .reset(reset),
        .sda(sda),
        .scl(scl),
        .temp_data(temp_data)     // temp_data armazena a temperatura vezes 16 em um registrador de 12 bits 
    );
    
    // ===================================================================================================
    // CONFIGURAÇÃO DO SET POINT

    logic [11:0] set_point;
    logic [11:0] set_point_ps2;
    logic rec_set_point;

    ps2_setpoint_config ps2_inst (
        .clk(clock),
        .rst(reset),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .send_set_point(rec_set_point),
        .set_point(set_point_ps2)
    );

    always_ff @( posedge clock or posedge reset ) begin
        if (reset) begin
            set_point <= 12'b000110010000;      // 25 graus de set point no reset
        end
        else begin
            // Ao apertar a tecla Enter, o modulo recebe o novo setpoint
            if(rec_set_point) set_point <= set_point_ps2;
        end
    end
    // ===================================================================================================

    logic [11:0] upper_hyst;
    assign upper_hyst = set_point + 12'b000000010000;
    logic [11:0] lower_hyst;
    assign lower_hyst = set_point - 12'b000000010000;

    
    typedef enum logic [1:0] { QUENTE = 2'd0, DENTRO = 2'd1, FRIO = 2'd2 } status_type;
    status_type status;

    always_comb begin
        if ( temp_data > upper_hyst ) status = QUENTE;
        else if ( temp_data < lower_hyst ) status = FRIO;
        else status = DENTRO;
    end
    // ===================================================================================================
    
    


    



    // ===================================================================================================
    // DAQUI PRA BAIXO É TUDO DISPLAY

    // Clock para o contador do display, 1kHz
    logic clk_cont;
    divisor_clock #(.DIVISOR(100_000), .DUTY_CYCLE(50) ) divisor_clock_inst (
        .clk_in(clock),
        .clk_out(clk_cont)
    );

    // Instanciando contador
    logic [$clog2(NUM_DISPLAYS)-1:0] cont;
    contador #(.MAX_VALUE(NUM_DISPLAYS)) contador_inst (
        .clk(clk_cont),
        .rst(reset),
        .cont(cont)
    );


    logic [7:0] display_en_inverted;
    decoder #(.IN_WIDTH($clog2(NUM_DISPLAYS))) decoder_inst (
        .in(cont),
        .out(display_en_inverted)
    );

    assign display_en = reset ? 8'b11111111 : ~display_en_inverted; // Inverte saída do decoder pois display_en é ativo baixo
    
    // ===================================================================================================
    // CONTANDO TEMPO
    
    logic clk_1hz;
    divisor_clock #(.DIVISOR(100_000_000), .DUTY_CYCLE(50) ) divisor_clock_1hz_inst (
        .clk_in(clock),
        .clk_out(clk_1hz)
    );

    logic [15:0] cont_time;
     contador #(.MAX_VALUE(65535)) contador_1hz_inst (
        .clk(clk_1hz),
        .rst(reset),
        .cont(cont_time)
    );

    // ===================================================================================================
    // MOSTRANDO TEMPO NO DISPLAY

    logic [3:0] minutos_dezena;
    logic [3:0] minutos_unidade;
    logic [3:0] segundos_dezena;
    logic [3:0] segundos_unidade;
    always_comb begin
        minutos_dezena = cont_time / 600;
        minutos_unidade = (cont_time / 60) % 10;
        segundos_dezena = (cont_time % 60) / 10;
        segundos_unidade = (cont_time % 10);
    end

    // ===================================================================================================
    // MOSTRANDO TEMPERATURA NO DISPLAY

    logic [3:0] temperatura_dezena;
    logic [3:0] temperatura_unidade;
    logic [3:0] temperatura_decimo;
    logic [3:0] temperatura_centesimo;
    temp_to_digits digits_temp (
        .temp(temp_data),
        .dezena(temperatura_dezena),
        .unidade(temperatura_unidade),
        .decimo(temperatura_decimo),
        .centesimo(temperatura_centesimo)
    );

    // ===================================================================================================
    // MOSTRANDO SET POINT NO DISPLAY

    logic [3:0] set_point_dezena;
    logic [3:0] set_point_unidade;
    assign set_point_dezena = ((set_point >> 4)/10)%10;
    assign set_point_unidade = (set_point >> 4) % 10;

    // ===================================================================================================


    always_comb begin
        case(cont)
            3'd0: display = (status==QUENTE) ? 7'b0110000 : (status==DENTRO) ? 7'b1100010 : 7'b0000001; // E | o | O
            3'd1: display = (status==QUENTE) ? 7'b1110000 : (status==DENTRO) ? 7'b1111010 : 7'b1101111; // t | r | I
            3'd2: display = (status==QUENTE) ? 7'b1101010 : (status==DENTRO) ? 7'b1110000 : 7'b1111010; // n | t | r
            3'd3: display = (status==QUENTE) ? 7'b0110000 : (status==DENTRO) ? 7'b1101010 : 7'b0111000; // E | n | F
            3'd4: display = (status==QUENTE) ? 7'b1100011 : (status==DENTRO) ? 7'b0110000 : 7'b1111111; // u | e | 
            3'd5: display = (status==QUENTE) ? 7'b0001100 : (status==DENTRO) ? 7'b1000010 : 7'b1111111; // q | d |
            3'd6: display = 7'b1111111;
            3'd7: display = 7'b1111111;
        endcase
    end


    logic subida_rec;   // Reconhece novo set point recebido e envia pra uart
    detector_de_borda borda_rec (
        .clock(clock),
        .data(rec_set_point),
        .subida(subida_rec),
        .descida()
    );


    logic [2:0] status_before;
    logic change_status;
    always_ff @(posedge clock) begin
        if(status_before != status) change_status <= 1'b1;
        else change_status <= 1'b0;
        status_before <= status;
    end

    logic tx_data_status;
    logic tx_done_status;
    uart_msg #(.MSG_TYPE(4)) uart_msg_status (
        .clock(clock),
        .reset(reset),
        .dezena('0),
        .unidade('0),
        .decimo('0),
        .centesimo('0),
        .min_dez(minutos_dezena),
        .min_uni(minutos_unidade),
        .seg_dez(segundos_dezena),
        .seg_uni(segundos_unidade),
        .start_uart(subida_rec),
        .tx_data(tx_data_status),
        .tx_done(tx_done_status)
    );

    logic tx_data_setpoint;
    logic tx_done_setpoint;
    uart_msg #(.MSG_TYPE(1)) uart_msg_setpoint (
        .clock(clock),
        .reset(reset),
        .dezena(set_point_dezena),
        .unidade(set_point_unidade),
        .decimo('0),
        .centesimo('0),
        .min_dez(minutos_dezena),
        .min_uni(minutos_unidade),
        .seg_dez(segundos_dezena),
        .seg_uni(segundos_unidade),
        .start_uart(subida_rec),
        .tx_data(tx_data_setpoint),
        .tx_done(tx_done_setpoint)
    );
    


    logic [11:0] max_temp;
    logic [11:0] min_temp;
    logic new_max;
    logic new_min;

    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            max_temp <= '0;
            min_temp <= 12'd2047;
        end
        else if(cont_time > 16'd1) begin
            if (temp_data > max_temp) begin
                new_max <= 1'b1;
                max_temp <= temp_data;
            end
            else new_max <= 1'b0;
            if (temp_data < min_temp) begin
                new_min <= 1'b1;
                min_temp <= temp_data;
            end
            else new_min <= 1'b0;
        end
    end

    logic tx_data_max;
    logic tx_done_max;
    uart_msg #(.MSG_TYPE(2)) uart_msg_max (
        .clock(clock),
        .reset(reset),
        .dezena(temperatura_dezena),
        .unidade(temperatura_unidade),
        .decimo(temperatura_decimo),
        .centesimo(temperatura_centesimo),
        .min_dez(minutos_dezena),
        .min_uni(minutos_unidade),
        .seg_dez(segundos_dezena),
        .seg_uni(segundos_unidade),
        .start_uart(new_max),
        .tx_data(tx_data_max),
        .tx_done(tx_done_max)
    );

    logic tx_data_min;
    logic tx_done_min;
    uart_msg #(.MSG_TYPE(3)) uart_msg_min (
        .clock(clock),
        .reset(reset),
        .dezena(temperatura_dezena),
        .unidade(temperatura_unidade),
        .decimo(temperatura_decimo),
        .centesimo(temperatura_centesimo),
        .min_dez(minutos_dezena),
        .min_uni(minutos_unidade),
        .seg_dez(segundos_dezena),
        .seg_uni(segundos_unidade),
        .start_uart(new_min),
        .tx_data(tx_data_min),
        .tx_done(tx_done_min)
    );

    assign tx_data = tx_data_status & tx_data_setpoint & tx_data_max & tx_data_min;
    assign tx_done = tx_done_status | tx_done_setpoint | tx_done_max | tx_done_min;


    vga_temperature teste (
        .*
    );

    assign sensor_good = (temperatura_decimo != 4'd9) & (temperatura_centesimo != 4'd3) 
                                                      & (temp_data < 12'd640);

endmodule
