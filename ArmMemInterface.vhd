--------------------------------------------------------------------------------
--	Schnittstelle zur Anbindung des RAM an die Busse des HWPR-Prozessors
--------------------------------------------------------------------------------
--	Datum:		??.??.2013
--	Version:	?.?
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.ArmConfiguration.all;
use work.armtypes.all; -- i added this library

entity ArmMemInterface is
	generic(
--------------------------------------------------------------------------------
--	Beide Generics sind fuer das HWPR nicht relevant und koennen von
--	Ihnen ignoriert werden.
--------------------------------------------------------------------------------
		SELECT_LINES				: natural range 0 to 2 := 1;
		EXTERNAL_ADDRESS_DECODING_INSTRUCTION : boolean := false);
	port (  RAM_CLK	:  in  std_logic;
		--	Instruction-Interface	
       		IDE		:  in std_logic;	
			IA		:  in std_logic_vector(31 downto 2);
			ID		: out std_logic_vector(31 downto 0);	
			IABORT	: out std_logic;
		--	Data-Interface
			DDE		:  in std_logic;
			DnRW	:  in std_logic;
			DMAS	:  in std_logic_vector(1 downto 0);
			DA 		:  in std_logic_vector(31 downto 0);
			DDIN	:  in std_logic_vector(31 downto 0);
			DDOUT	: out std_logic_vector(31 downto 0);
			DABORT	: out std_logic);
end entity ArmMemInterface;

architecture behave of ArmMemInterface is

signal hilfsig_a : std_logic_vector(31 downto 0);
signal hilfsig_b : std_logic_vector(31 downto 0);
signal hoch_sig : std_logic_vector (31 downto 0) := (others => 'Z');
signal WEB_Total : std_logic_vector(3 downto 0) ;
signal DAbort1 : std_logic;
signal DA_abgerundet : std_logic_vector(13 downto 2);

begin	
Anbindung_des_Speichers : entity work.ArmRAMB_4kx32(behavioral)
     port map(
                RAM_CLK => RAM_CLK,
                ENA   =>  IDE,               
                ADDRA =>  IA(13 downto 2), 
                WEB   =>  WEB_Total,
                ENB   =>  DDE , 
                ADDRB =>  DA_abgerundet, 
                DIB   =>  DDIN,   
                DOA   =>  hilfsig_a ,    
                DOB   =>  hilfsig_b); 

    


 ID <= hilfsig_a  when IDE = '1' else  
       hoch_sig  ; 
 
      

	

 IABORT <= 'Z' when IDE = '0' else 
           '1' when IDE = '1' and (to_Integer (unsigned (IA)) *4 < to_Integer (unsigned (INST_LOW_ADDR)) or  to_Integer (unsigned (IA)) *4 >to_Integer (unsigned (INST_HIGH_ADDR))) else
           '0'; 

      

 DDOUT <= hilfsig_b when DDE = '1' and DnRW = '0'   else  
         hoch_sig ; 



     
  
process(DMAS, DDE, DnRW, DAbort1, DA)
begin  
    if (DDE = '0' or DnRW = '0' or DAbort1 = '1') then
    WEB_Total  <= "0000";
    else
       case DMAS is
          when DMAS_BYTE =>
              case DA(1 downto 0) is
                 when "00" =>
                   WEB_Total  <= "0001";
                 when "01" =>
                    WEB_Total  <= "0010";
                 when "10" =>
                   WEB_Total  <= "0100";
                 when "11" =>
                    WEB_Total  <= "1000";
                 when others =>
                    WEB_Total  <= "0000"; 
           end case;
        when DMAS_HWORD =>
            case DA(1) is
                when '0' =>
                    WEB_Total  <= "0011";
                when '1' =>
                    WEB_Total  <= "1100";
                when others =>
                    WEB_Total  <= "0000"; 
            end case;
        when DMAS_WORD =>
            WEB_Total  <= "1111";
        when others =>
            WEB_Total  <= "0000"; 
    end case;
   end if;
end process;

  
 DA_abgerundet <=  DA(13 downto 4) & "00" when (DnRW = '0' and DAbort1 ='1') else
                   DA(13 downto 2) ;		
   process (DDE, DMAS, DA) 
   begin       
    if DDE = '0' then
                       DAbort1 <= 'Z';
    elsif DMAS = DMAS_RESERVED then
                       DAbort1 <= '1'; 
    elsif (DA(0) = '1' and DMAS /= DMAS_BYTE) then
                       DAbort1 <= '1'; 
    elsif (DA(1) = '1' and DMAS = DMAS_WORD) then
                       DAbort1 <= '1'; 
    else
                       DAbort1 <= '0';
    end if;
    end process;
                    
 
 DABORT <= DAbort1;

end architecture behave;

