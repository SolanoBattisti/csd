        else if ((h_count >= X2) && (h_count < X2 + 10) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min1[h_count-X2][v_count-Y1];
        end
        else if ((h_count >= X2 + 9) && (h_count < X2 + 19) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min2[h_count-X2][v_count-Y2];
        end
        else if ((h_count >= X2 + 20) && (h_count < X2 + 30) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min3[h_count-X3][v_count-Y3];
        end
        else if ((h_count >= X2 + 29) && (h_count < X2 + 39) && 
            (v_count >= Y1) && (v_count < Y1 + 10)) begin

            in_object = matrix_min4[h_count-X4][v_count-Y4];
        end
        if ((h_count >= X2 + 19) && (h_count < X2 + 21) && // ponto
            (v_count >= YP) && (v_count < YP + 2)) begin

            in_object = 1'b1;
        end