module stopwatch(

    input wire clk,
    input wire reset,
    input wire start_stop,
    //Digital clock
    input wire clock_select,  //SW1...時計表示切り替え
    //input wire clock_reset,   //SW2...時計リセット
    input wire timer_up,   //BTNU...+1 minute
    input wire timer_down, //BTND...-1 minute
    
    //an(ode)...4bit,seg(ment)...7bit 0 start
    output reg [3:0] an,
    output reg [6:0] seg,
    
    output reg dp,
    output wire led
);

    //20bit
   reg [19:0] tick_counter;
   
reg tick;

//posedge...Positive Edge
//posedge...0→1, nesedge1→0
always @(posedge clk or posedge reset) begin
    if (reset) begin
        tick_counter <= 0;
        tick <= 0;
    end
    //100MHz→1*10^8clocks=1second
    //10ms毎に生成 10ms=0.01s→1*10^8*0.01=1*10^6
    else if (tick_counter == 999999) begin
        tick_counter <= 0;
        tick <= 1;
    end
    else begin
        tick_counter <= tick_counter + 1;
        //LOW(0)に戻す
        tick <= 0;
    end
end

//動作と停止の切り替え
reg running;

always @(posedge clk or posedge reset)begin
    if(reset)begin
    running <= 0;
    end
    else begin
        running <=start_stop;
    end
end

//7セグメントの桁を切り替える
reg[6:0] centiseconds;//(00~99)
reg[3:0] seconds_ones;//(0~9)
reg[3:0] seconds_tens;//(0~9)

always @(posedge clk or posedge reset) begin
    if (reset)begin
        centiseconds <= 0;
        seconds_ones <= 0;
        seconds_tens <= 0;
    end
    else if (tick && running) begin
        if(centiseconds==99) begin
            centiseconds <=0;
            
            if(seconds_ones==9)begin
                seconds_ones <=0;
                
                if(seconds_tens==9)begin
                    seconds_tens <=0;
                end
              else begin
                seconds_tens <=seconds_tens + 1;
              end
             end
             else begin
                seconds_ones<=seconds_ones+1;
             end
        end
        else begin
             centiseconds <= centiseconds + 1;
        end
    end
end

//Refresh counter
reg [1:0] digit_select;
reg [3:0] digit_value;

reg [16:0] refresh_counter;

always @(posedge clk or posedge reset) begin
    if(reset)begin
        refresh_counter <=0;
        digit_select <=0;
    end
    else begin
        if(refresh_counter==99999)begin
            refresh_counter <=0;
            digit_select <=digit_select+1;
        end
        else begin
            refresh_counter<=refresh_counter+1;
        end
    end
end

/*always @(*)begin
    case(digit_select)
        2'b00: digit_value = centiseconds %10;
        2'b01: digit_value = centiseconds /10;
        2'b10: digit_value = seconds_ones;
        2'b11: digit_value = seconds_tens;
        default: digit_value=0;
    endcase
end*/

always @(*) begin

    if (clock_select == 1'b0) begin
        //Stopwatch mode
        //%10...10で割った余り　/10...割り算
        case (digit_select)
            2'b00: digit_value = centiseconds %10;
            2'b01: digit_value = centiseconds /10;
            2'b10: digit_value = seconds_ones;
            2'b11: digit_value = seconds_tens;
            default: digit_value = 0;
        endcase
    end

    else begin
       // Timer mode
        case (digit_select)
            2'b00: digit_value = timer_seconds %10;
            2'b01: digit_value = timer_seconds /10;
            2'b10: digit_value = timer_minutes %10;
            2'b11: digit_value = timer_minutes /10;
            default: digit_value = 0;
        endcase
    end

end

//anode control...点灯する桁を選ぶ
always @(*) begin

   case (digit_value)
    
        4'd0: seg = 7'b0000001;
        4'd1: seg = 7'b1001111;
        4'd2: seg = 7'b0010010;
        4'd3: seg = 7'b0000110;
        4'd4: seg = 7'b1001100;
        4'd5: seg = 7'b0100100;
        4'd6: seg = 7'b0100000;
        4'd7: seg = 7'b0001111;
        4'd8: seg = 7'b0000000;
        4'd9: seg = 7'b0000100;
        
        default: seg = 7'b1111111;

   endcase

end

always @(*) begin
    case(digit_select)
        //右端
        2'b00: an=4'b1110;
        //右から2番目
        2'b01: an=4'b1101;
        //右から3番目
        2'b10: an=4'b1011;
        //左端
        2'b11: an=4'b0111;
        default: an=4'b1111;
     endcase
end

//小数点 1/100秒の間
/*always @(*) begin
    case(digit_select)
    2'b10: dp=1'b0;//点灯
    default :dp=1'b1;//消灯
    endcase
end*/

always @(*) begin
    if (clock_select == 1'b0) begin
        // Stopwatch mode
        case (digit_select)
        //3桁目を表示しているとき、小数点を点灯
            2'b10: dp =1'b0;
            //それ以外の桁では消灯
            default: dp =1'b1;
        endcase
    end
    else begin
        // Clock mode
        case (digit_select)
            2'b10: dp =1'b0;
            default: dp =1'b1;
        endcase
    end
end

//Digital clock
//1-second pulse generator
reg [26:0] clock_counter;//27ビット レジスタ
reg clock_tick;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        clock_counter <=0;
        clock_tick <=0;
    end
    else if (clock_counter==99999999) begin
        clock_counter <=0;
        clock_tick <=1;
    end
    else begin
        clock_counter <=clock_counter + 1;
        clock_tick <=0;
    end
end

//Digital Clock
reg [5:0] clock_seconds; // 0~59 6ビット(2^6=64 0~63)
reg [5:0] clock_minutes; // 0~59(~63)
reg [4:0] clock_hours; // 0~23　５ビット(2^5=32 0~31)

//Timer registers
reg [5:0] timer_minutes;
reg [5:0] timer_seconds;

//Timer finished flag
reg timer_finished;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        timer_finished <=0;
    end
    else if (clock_select && !running &&
             (timer_up_pulse || timer_down_pulse)) begin
        timer_finished <=0;
    end
    else if (clock_select && running && clock_tick &&
             timer_minutes ==0 && timer_seconds ==1) begin
        timer_finished <=1;
    end
end
 
always @(posedge clk or posedge reset) begin
    if (reset) begin
        clock_seconds <=0;
        clock_minutes <=0;
        clock_hours <=0;
    end
    else if (clock_tick) begin

        if (clock_seconds ==59) begin
            clock_seconds <=0;

            if (clock_minutes ==59) begin
                clock_minutes <=0;

                if (clock_hours ==23) begin
                    clock_hours <=0;
                end
                else begin
                    clock_hours <=clock_hours +1;
                end

            end
            else begin
                clock_minutes <=clock_minutes +1;
            end

        end
        else begin
            clock_seconds <=clock_seconds +1;
        end

    end
end


// Timer setting and countdown
always @(posedge clk or posedge reset) begin
    if (reset) begin
        timer_minutes <=0;
        timer_seconds <=0;
    end
    else if (clock_select == 1'b1) begin

        if (!running) begin
            if (timer_up_pulse) begin
                if (timer_minutes ==59)
                    timer_minutes <=0;
                else
                    timer_minutes <=timer_minutes + 1;

                timer_seconds <=0;
            end
            else if (timer_down_pulse) begin
                if (timer_minutes >0)
                    timer_minutes <= timer_minutes -1;

                timer_seconds <=0;
            end
        end

        else if (clock_tick) begin
            if (timer_minutes >0 || timer_seconds >0) begin
                if (timer_seconds ==0) begin
                    timer_seconds <=59;
                    timer_minutes <=timer_minutes -1;
                end
                else begin
                    timer_seconds <= timer_seconds -1;
                end
            end
        end
    end
end

//Button previous state ボタン状態の保存
reg timer_up_prev;
reg timer_down_prev;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        timer_up_prev <=0;
        timer_down_prev <=0;
    end
    else begin
        timer_up_prev <=timer_up;
        timer_down_prev <=timer_down;
    end
end

wire timer_up_pulse = timer_up && !timer_up_prev;
wire timer_down_pulse = timer_down && !timer_down_prev;

//LED blinking　タイマー終了後に点滅
reg [25:0] blink_counter;
reg blink_state;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        blink_counter <=0;
        blink_state <=0;
    end
    else if (timer_finished) begin
        //0.5秒
        if (blink_counter ==49999999) begin
            blink_counter <=0;
            blink_state <= ~blink_state;
        end
        else begin
            blink_counter <=blink_counter +1;
        end
    end
    else begin
        blink_counter <=0;
        blink_state <=0;
    end
end

assign led = timer_finished && blink_state;

endmodule
