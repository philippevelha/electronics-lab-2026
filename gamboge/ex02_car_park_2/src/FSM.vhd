library ieee;
use ieee.std_logic_1164.all;

entity fsm is
    generic (
        PARKING_CAPACITY : integer := 7
    );
    port (
        clk                    : in  std_logic;
        nrst                   : in  std_logic;
        -- Sensors
        sensor_A_Gin1          : in  std_logic;
        sensor_B_Gin1          : in  std_logic;
        sensor_A_Gin2          : in  std_logic;
        sensor_B_Gin2          : in  std_logic;
        sensor_A_Gout1         : in  std_logic;
        sensor_B_Gout1         : in  std_logic;
        sensor_A_Gout2         : in  std_logic;
        sensor_B_Gout2         : in  std_logic;
        -- Datapath Feedback
        car_count              : in  integer range 0 to PARKING_CAPACITY;
        payment_done           : in  std_logic;
        -- Outputs
        barrier_Gin1           : out std_logic;
        barrier_Gin2           : out std_logic;
        barrier_Gout1          : out std_logic;
        barrier_Gout2          : out std_logic;
        payment_request        : out std_logic;
        payment_accepted_Gout1 : out std_logic;
        payment_accepted_Gout2 : out std_logic;
        inc_Gin1               : out std_logic;
        inc_Gin2               : out std_logic;
        dec_Gout1               : out std_logic;
        dec_Gout2               : out std_logic
    );
end entity fsm;

architecture Behavioral of fsm is

    type gate_state_type is (IDLE, CAR_DETECTED, CAR_ENTERING, CAR_ENTERED);
    type exit_state_type is (IDLE, WAIT_PAYMENT, PAYMENT_OK, CAR_EXITING, CAR_EXITED);

    signal state_Gin1, next_state_Gin1   : gate_state_type;
    signal state_Gin2, next_state_Gin2   : gate_state_type;
    signal state_Gout1, next_state_Gout1 : exit_state_type;
    signal state_Gout2, next_state_Gout2 : exit_state_type;

    signal sensor_A_Gin1_prev, sensor_B_Gin1_prev   : std_logic := '0';
    signal sensor_A_Gin2_prev, sensor_B_Gin2_prev   : std_logic := '0';
    signal sensor_A_Gout1_prev, sensor_B_Gout1_prev : std_logic := '0';
    signal sensor_A_Gout2_prev, sensor_B_Gout2_prev : std_logic := '0';

    -- Internal signals to resolve multi-driver conflict on payment_request
    signal payment_request_Gout1 : std_logic := '0';
    signal payment_request_Gout2 : std_logic := '0';

begin

    -- State register process
    stateregister : process (clk, nrst)
    begin
        if nrst = '0' then
            state_Gin1  <= IDLE;
            state_Gin2  <= IDLE;
            state_Gout1 <= IDLE;
            state_Gout2 <= IDLE;

            sensor_A_Gin1_prev  <= '0';
            sensor_B_Gin1_prev  <= '0';
            sensor_A_Gin2_prev  <= '0';
            sensor_B_Gin2_prev  <= '0';
            sensor_A_Gout1_prev <= '0';
            sensor_B_Gout1_prev <= '0';
            sensor_A_Gout2_prev <= '0';
            sensor_B_Gout2_prev <= '0';
        elsif rising_edge(clk) then
            state_Gin1  <= next_state_Gin1;
            state_Gin2  <= next_state_Gin2;
            state_Gout1 <= next_state_Gout1;
            state_Gout2 <= next_state_Gout2;

            sensor_A_Gin1_prev  <= sensor_A_Gin1;
            sensor_B_Gin1_prev  <= sensor_B_Gin1;
            sensor_A_Gin2_prev  <= sensor_A_Gin2;
            sensor_B_Gin2_prev  <= sensor_B_Gin2;
            sensor_A_Gout1_prev <= sensor_A_Gout1;
            sensor_B_Gout1_prev <= sensor_B_Gout1;
            sensor_A_Gout2_prev <= sensor_A_Gout2;
            sensor_B_Gout2_prev <= sensor_B_Gout2;
        end if;
    end process stateregister;

    -- Entry Gate 1 FSM
    gin1: process(state_Gin1, sensor_A_Gin1, sensor_B_Gin1,
                  sensor_A_Gin1_prev, sensor_B_Gin1_prev, car_count)
    begin
        next_state_Gin1 <= state_Gin1;
        barrier_Gin1    <= '0';
        inc_Gin1        <= '0';

        case state_Gin1 is
            when IDLE =>
                if sensor_A_Gin1 = '1' and car_count < PARKING_CAPACITY then
                    next_state_Gin1 <= CAR_DETECTED;
                end if;

            when CAR_DETECTED =>
                barrier_Gin1 <= '1';
                if sensor_A_Gin1 = '0' then
                    next_state_Gin1 <= IDLE;
                elsif sensor_B_Gin1 = '1' then
                    next_state_Gin1 <= CAR_ENTERING;
                end if;

            when CAR_ENTERING =>
                barrier_Gin1 <= '1';
                if sensor_A_Gin1 = '0' and sensor_B_Gin1 = '1' then 
                    next_state_Gin1 <= CAR_ENTERED;
                elsif sensor_A_Gin1 = '1' and sensor_B_Gin1 = '0' then
                    next_state_Gin1 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin1 <= '1';
                if sensor_B_Gin1 = '0' then
                    inc_Gin1        <= '1';
                    next_state_Gin1 <= IDLE;
                end if;
        end case;
    end process gin1;

    -- Entry Gate 2 FSM
    gin2: process(state_Gin2, sensor_A_Gin2, sensor_B_Gin2,
                  sensor_A_Gin2_prev, sensor_B_Gin2_prev, car_count)
    begin
        next_state_Gin2 <= state_Gin2;
        barrier_Gin2    <= '0';
        inc_Gin2        <= '0';

        case state_Gin2 is
            when IDLE =>
                if sensor_A_Gin2 = '1' and car_count < PARKING_CAPACITY then
                    next_state_Gin2 <= CAR_DETECTED;
                end if;

            when CAR_DETECTED =>
                barrier_Gin2 <= '1';
                if sensor_A_Gin2 = '0' then
                    next_state_Gin2 <= IDLE;
                elsif sensor_B_Gin2 = '1' then
                    next_state_Gin2 <= CAR_ENTERING;
                end if;

            when CAR_ENTERING =>
                barrier_Gin2 <= '1';
                if sensor_A_Gin2 = '0' and sensor_B_Gin2 = '1' then 
                    next_state_Gin2 <= CAR_ENTERED;
                elsif sensor_A_Gin2 = '1' and sensor_B_Gin2 = '0' then
                    next_state_Gin2 <= CAR_DETECTED;
                end if;

            when CAR_ENTERED =>
                barrier_Gin2 <= '1';
                if sensor_B_Gin2 = '0' then
                    inc_Gin2        <= '1';
                    next_state_Gin2 <= IDLE;
                end if;
        end case;
    end process gin2;

    -- Exit Gate 1 FSM
    gout1: process(state_Gout1, sensor_A_Gout1, sensor_B_Gout1,
                  payment_done, car_count, sensor_A_Gout1_prev, sensor_B_Gout1_prev)
    begin
        next_state_Gout1       <= state_Gout1;
        barrier_Gout1          <= '0';
        payment_request_Gout1  <= '0';
        payment_accepted_Gout1 <= '0';
        dec_Gout1              <= '0';

        case state_Gout1 is
            when IDLE =>
                if sensor_A_Gout1 = '1' and car_count > 0 then 
                    next_state_Gout1 <= WAIT_PAYMENT;  
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout1 <= '1';
                if payment_done = '1' then
                    next_state_Gout1 <= PAYMENT_OK;
                elsif sensor_A_Gout1 = '0' then
                    next_state_Gout1 <= IDLE;
                end if;

            when PAYMENT_OK =>
               barrier_Gout1 <= '1'; 
                payment_accepted_Gout1 <= '1';
                if sensor_B_Gout1 = '1' then 
                    next_state_Gout1 <= CAR_EXITING;
                elsif sensor_A_Gout1 = '0' then
                    next_state_Gout1 <= IDLE;
                end if;

            when CAR_EXITING =>
                barrier_Gout1 <= '1';
                if sensor_A_Gout1 = '0' and sensor_B_Gout1 = '1' then 
                    next_state_Gout1 <= CAR_EXITED;
                elsif sensor_A_Gout1 = '1' and sensor_B_Gout1 = '0' then
                    next_state_Gout1 <= PAYMENT_OK;
                end if;
                    
            when CAR_EXITED =>
                barrier_Gout1 <= '1';
                if sensor_B_Gout1 = '0' then 
                    dec_Gout1        <= '1';
                    next_state_Gout1 <= IDLE;
                end if;
        end case;
    end process gout1;

    -- Exit Gate 2 FSM
    gout2: process(state_Gout2, sensor_A_Gout2, sensor_B_Gout2,
                  payment_done, car_count, sensor_A_Gout2_prev, sensor_B_Gout2_prev)
    begin
        next_state_Gout2       <= state_Gout2;
        barrier_Gout2          <= '0';
        payment_request_Gout2  <= '0';
        payment_accepted_Gout2 <= '0';
        dec_Gout2              <= '0';

        case state_Gout2 is
            when IDLE =>
                if sensor_A_Gout2 = '1' and car_count > 0 then 
                    next_state_Gout2 <= WAIT_PAYMENT;  
                end if;

            when WAIT_PAYMENT =>
                payment_request_Gout2 <= '1';
                if payment_done = '1' then
                    next_state_Gout2 <= PAYMENT_OK;
                elsif sensor_A_Gout2 = '0' then
                    next_state_Gout2 <= IDLE;
                end if;

            when PAYMENT_OK =>
                barrier_Gout2 <= '1';
                payment_accepted_Gout2 <= '1';
                if sensor_B_Gout2 = '1' then 
                    next_state_Gout2 <= CAR_EXITING;
                elsif sensor_A_Gout2 = '0' then
                    next_state_Gout2 <= IDLE;
                end if;

            when CAR_EXITING =>
                barrier_Gout2 <= '1';
                if sensor_A_Gout2 = '0' and sensor_B_Gout2 = '1' then 
                    next_state_Gout2 <= CAR_EXITED;
                elsif sensor_A_Gout2 = '1' and sensor_B_Gout2 = '0' then
                    next_state_Gout2 <= PAYMENT_OK;
                end if;
                    
            when CAR_EXITED =>
                barrier_Gout2 <= '1';
                if sensor_B_Gout2 = '0' then 
                    dec_Gout2        <= '1';
                    next_state_Gout2 <= IDLE;
                end if;
        end case;
    end process gout2;

    -- Combined output assignment for payment request
    payment_request <= payment_request_Gout1 or payment_request_Gout2;

end architecture Behavioral;