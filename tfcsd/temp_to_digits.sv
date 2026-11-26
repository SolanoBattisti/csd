module temp_to_digits (
    input logic [11:0] temp,
    output logic [3:0] dezena,
    output logic [3:0] unidade,
    output logic [3:0] decimo,
    output logic [3:0] centesimo
);

    logic [21:0] pre_temp;
    assign pre_temp = (temp * 100);

    logic [21:0] temperature;
    assign temperature = pre_temp >> 4;

    always_comb begin 
        dezena = (temperature / 1000) % 10;
        unidade = (temperature / 100) % 10;
        decimo = (temperature / 10) % 10;
        centesimo = (temperature % 10);
    end


endmodule