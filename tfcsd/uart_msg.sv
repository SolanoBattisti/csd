// FUNCIONANDO PERFEITAMENTE
// MENSAGEM: "Novo Set Point: XX"

module uart_msg #(
    parameter int MSG_TYPE = 0      // 1 - Novo Set Point | 2 - Novo Máx | 3 - Novo Mín | 4 - Mudança de Status   
)(
    input logic clock,
    input logic reset,
    input logic [3:0] dezena,
    input logic [3:0] unidade,
    input logic [3:0] decimo,
    input logic [3:0] centesimo,
    input logic [3:0] min_dez,
    input logic [3:0] min_uni,
    input logic [3:0] seg_dez,
    input logic [3:0] seg_uni,
    input logic start_uart,

    output logic tx_data,
    output logic tx_done
);
    localparam int WIDTH_MSG = 200;

    logic [7:0] ascii_dezena;
    logic [7:0] ascii_unidade;
    logic [7:0] ascii_decimo;
    logic [7:0] ascii_centesimo;
    logic [7:0] ascii_min_dez;
    logic [7:0] ascii_min_uni;
    logic [7:0] ascii_seg_dez;
    logic [7:0] ascii_seg_uni;

    assign ascii_dezena = ({4'h0, dezena}) + 8'h30;
    assign ascii_unidade = ({4'h0, unidade}) + 8'h30;
    assign ascii_decimo = ({4'h0, decimo}) + 8'h30;
    assign ascii_centesimo = ({4'h0, centesimo}) + 8'h30;
    assign ascii_min_dez = ({4'h0, min_dez}) + 8'h30;
    assign ascii_min_uni = ({4'h0, min_uni}) + 8'h30;
    assign ascii_seg_dez = ({4'h0, seg_dez}) + 8'h30;
    assign ascii_seg_uni = ({4'h0, seg_uni}) + 8'h30;

    // logic [7:0] ascii_01;
    // logic [7:0] ascii_02;
    // logic [7:0] ascii_03;
    // logic [7:0] ascii_04;
    // logic [7:0] ascii_05;
    // logic [7:0] ascii_06;

    // assign ascii_01 = (status=2'd0) ? 8'h20 : (status=2'd1) ? 8'h4E : 8'h41;
    // assign ascii_02 = (status=2'd0) ? 8'h4E : (status=2'd1) ? 8'h4F : 8'h42;
    // assign ascii_03 = (status=2'd0) ? 8'h43 : (status=2'd1) ? 8'h52 : 8'h41;
    // assign ascii_04 = (status=2'd0) ? 8'h49 : (status=2'd1) ? 8'h4D : 8'h49;
    // assign ascii_05 = (status=2'd0) ? 8'h4D : (status=2'd1) ? 8'h41 : 8'h58;
    // assign ascii_06 = (status=2'd0) ? 8'h41 : (status=2'd1) ? 8'h4C : 8'h4F;

    logic [WIDTH_MSG-1:0] full_tx_data;


    generate
        if(MSG_TYPE == 1) begin
            // "XX:xx Set Point: YY"
            assign full_tx_data =  {{1'b1, 8'h0A, 1'b0}, {1'b1, ascii_unidade, 1'b0}, 
                {1'b1, ascii_dezena, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, 8'h3A, 1'b0}, {1'b1, 8'h74, 1'b0}, {1'b1, 8'h6E, 1'b0}, 
                {1'b1, 8'h69, 1'b0}, {1'b1, 8'h6F, 1'b0}, {1'b1, 8'h50, 1'b0}, {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h74, 1'b0}, {1'b1, 8'h65, 1'b0}, {1'b1, 8'h53, 1'b0}, {1'b1, 8'h20, 1'b0}, 
                {1'b1, ascii_seg_uni, 1'b0}, {1'b1, ascii_seg_dez, 1'b0}, 
                {1'b1, 8'h3A, 1'b0}, {1'b1, ascii_min_uni, 1'b0}, {1'b1, ascii_min_dez, 1'b1}};
        end
        else if(MSG_TYPE == 2) begin
            // "XX:xx Max: YY.yy"
            assign full_tx_data =  {{1'b1, 8'h0A, 1'b0}, {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, 8'h20, 1'b0}, {1'b1, ascii_centesimo, 1'b0}, {1'b1, ascii_decimo, 1'b0}, 
                {1'b1, ascii_unidade, 1'b0}, {1'b1, ascii_dezena, 1'b0}, {1'b1, 8'h20, 1'b0}, {1'b1, 8'h3A, 1'b0}, 
                {1'b1, 8'h78, 1'b0}, {1'b1, 8'h61, 1'b0}, {1'b1, 8'h4D, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, ascii_seg_uni, 1'b0}, {1'b1, ascii_seg_dez, 1'b0}, 
                {1'b1, 8'h3A, 1'b0}, {1'b1, ascii_min_uni, 1'b0}, {1'b1, ascii_min_dez, 1'b1}};
        end
        else if(MSG_TYPE == 3) begin
            // "XX:xx Min: YY.yy"
            assign full_tx_data =  {{1'b1, 8'h0A, 1'b0}, {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, 8'h20, 1'b0}, {1'b1, ascii_centesimo, 1'b0}, {1'b1, ascii_decimo, 1'b0}, 
                {1'b1, ascii_unidade, 1'b0}, {1'b1, ascii_dezena, 1'b0}, {1'b1, 8'h20, 1'b0}, {1'b1, 8'h3A, 1'b0}, 
                {1'b1, 8'h6E, 1'b0}, {1'b1, 8'h69, 1'b0}, {1'b1, 8'h4D, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, ascii_seg_uni, 1'b0}, {1'b1, ascii_seg_dez, 1'b0}, 
                {1'b1, 8'h3A, 1'b0}, {1'b1, ascii_min_uni, 1'b0}, {1'b1, ascii_min_dez, 1'b1}};
        end
        else if(MSG_TYPE == 4) begin
            assign full_tx_data =  {{1'b1, 8'h0A, 1'b0}, {1'b1, 8'h20, 1'b0}, 
                {1'b1, 8'h75, 1'b0}, 
                {1'b1, 8'h6F, 1'b0}, {1'b1, 8'h64, 1'b0}, {1'b1, 8'h75, 1'b0}, {1'b1, 8'h6D, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, 8'h73, 1'b0}, {1'b1, 8'h75, 1'b0}, {1'b1, 8'h74, 1'b0}, 
                {1'b1, 8'h61, 1'b0}, {1'b1, 8'h74, 1'b0}, {1'b1, 8'h53, 1'b0}, 
                {1'b1, 8'h20, 1'b0}, {1'b1, ascii_seg_uni, 1'b0}, {1'b1, ascii_seg_dez, 1'b0}, 
                {1'b1, 8'h3A, 1'b0}, {1'b1, ascii_min_uni, 1'b0}, {1'b1, ascii_min_dez, 1'b1}};
        end
    endgenerate

    // ASCII FOR EACH DIGIT OF THE MESSAGE (FROM LAST TO FIRST DIGIT), EACH ATTACHED TO THE START AND STOP BITS
    assign full_tx_data =  {{1'b1, 8'h0A, 1'b0}, {1'b1, ascii_unidade, 1'b0}, {1'b1, ascii_dezena, 1'b0}, 
                            {1'b1, 8'h20, 1'b0}, {1'b1, 8'h3A, 1'b0}, {1'b1, 8'h74, 1'b0}, 
                            {1'b1, 8'h6E, 1'b0}, {1'b1, 8'h69, 1'b0}, {1'b1, 8'h6F, 1'b0}, {1'b1, 8'h50, 1'b0}, 
                            {1'b1, 8'h20, 1'b0}, {1'b1, 8'h74, 1'b0}, {1'b1, 8'h65, 1'b0}, {1'b1, 8'h53, 1'b0}, 
                            {1'b1, 8'h20, 1'b0}, {1'b1, 8'h6F, 1'b0}, {1'b1, 8'h76, 1'b0}, {1'b1, 8'h6F, 1'b0}, 
                            {1'b1, 8'h4E, 1'b0}};

    logic uart_clk;

    divisor_clock #(.DIVISOR(10_417), .DUTY_CYCLE(50) ) divisor_uart_clk (
        .clk_in(clock),
        .clk_out(uart_clk)
    );

    
    // State Machine UART

    typedef enum logic { IDLE, DATA } state_t;

    state_t current_state_uart;
    state_t next_state_uart;

    always_ff @(posedge clock or posedge reset) begin
        if (reset)    current_state_uart <= IDLE;
        else        current_state_uart <= next_state_uart;
    end

    logic [7:0] cont_uart; 
    logic cont_uart_rst;   
    assign cont_uart_rst = (current_state_uart == DATA) ? 1'b0 : 1'b1;

    contador #(.MAX_VALUE(WIDTH_MSG+1)) cont_uart_inst (
        .clk(uart_clk),
        .rst(cont_uart_rst),
        .cont(cont_uart)
    );



    always_comb begin
        case (current_state_uart)
            IDLE:       next_state_uart = (start_uart) ? DATA : IDLE;
            DATA:       next_state_uart = (cont_uart == WIDTH_MSG+1) ? IDLE : DATA;
            default:    next_state_uart = IDLE;
        endcase
    end

    always_ff @(negedge uart_clk) begin
        if(current_state_uart == DATA) begin
            tx_data <= full_tx_data[cont_uart-1];
        end
        else begin 
            tx_data <= 1'b1;
        end
    end

    assign tx_done = (current_state_uart == DATA) ? 1'b0 : 1'b1;

endmodule