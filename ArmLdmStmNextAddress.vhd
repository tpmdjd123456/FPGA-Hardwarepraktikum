library ieee;
use ieee.std_logic_1164.all;
 
entity ArmLdmStmNextAddress is
    port(
        SYS_RST         : in std_logic;
        SYS_CLK         : in std_logic;
        LNA_LOAD_REGLIST    : in std_logic;
        LNA_HOLD_VALUE      : in std_logic;
        LNA_REGLIST         : in std_logic_vector(15 downto 0);
        LNA_ADDRESS         : out std_logic_vector(3 downto 0);
        LNA_CURRENT_REGLIST_REG : out std_logic_vector(15 downto 0)
        );
end entity ArmLdmStmNextAddress;
 
architecture behave of ArmLdmStmNextAddress is
 
    component ArmPriorityVectorFilter
        port(
            PVF_VECTOR_UNFILTERED   : in std_logic_vector(15 downto 0);
            PVF_VECTOR_FILTERED : out std_logic_vector(15 downto 0)
        );
    end component ArmPriorityVectorFilter;
 
signal NOT_FILTRED  : std_logic_vector (15 downto 0) := (others => '0') ;
signal FILTRED : std_logic_vector (15 downto 0) ;
signal HIGHER_PRIO , i : integer := 0 ;
 
begin
    CURRENT_REGLIST_FILTER : ArmPriorityVectorFilter
        port map(
            PVF_VECTOR_UNFILTERED   => NOT_FILTRED ,
            PVF_VECTOR_FILTERED => FILTRED
        );
 
 
 
        process(FILTRED)
        begin
            HIGHER_PRIO <= 0; 
            for i in 0 to 15 loop
                if FILTRED(i) = '1' then
                    HIGHER_PRIO <= i;
                    exit; 
                end if;
            end loop;
        end process;
 
process (SYS_CLK,SYS_RST)
    begin
   
        if (rising_edge(SYS_CLK)) then
            if SYS_RST = '1' then
               NOT_FILTRED <= (others => '0');
            end if ;
       
            if LNA_LOAD_REGLIST = '1' then
                NOT_FILTRED <= LNA_REGLIST ;
            end if ;
           
            if LNA_LOAD_REGLIST = '0' and LNA_HOLD_VALUE = '0' then
                NOT_FILTRED(HIGHER_PRIO) <= '0' ;
            end if ;
   
   
        end if ;
 
end process ;
 
LNA_ADDRESS <= "0000" when HIGHER_PRIO = 0 else
               "0001" when HIGHER_PRIO = 1 else
               "0010" when HIGHER_PRIO = 2 else
               "0011" when HIGHER_PRIO = 3 else
               "0100" when HIGHER_PRIO = 4 else
               "0101" when HIGHER_PRIO = 5 else
               "0110" when HIGHER_PRIO = 6 else
               "0111" when HIGHER_PRIO = 7 else
               "1000" when HIGHER_PRIO = 8 else
               "1001" when HIGHER_PRIO = 9 else
               "1010" when HIGHER_PRIO = 10 else
               "1011" when HIGHER_PRIO = 11 else
               "1100" when HIGHER_PRIO = 12 else
               "1101" when HIGHER_PRIO = 13 else
               "1110" when HIGHER_PRIO = 14 else
               "1111" when HIGHER_PRIO = 15 else
               "0000";
               
LNA_CURRENT_REGLIST_REG <= NOT_FILTRED ;
 
end architecture behave;