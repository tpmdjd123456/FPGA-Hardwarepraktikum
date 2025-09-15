--------------------------------------------------------------------------------
-- 	Barrelshifter fuer LSL, LSR, ASR, ROR mit Shiftweiten von 0 bis 3 (oder 
--	generisch n-1) Bit. 
--------------------------------------------------------------------------------
--	Datum:		??.??.2013
--	Version:	?.?
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

entity ArmBarrelShifter is
--------------------------------------------------------------------------------
--	Breite der Operanden (n) und die Zahl der notwendigen
--	Multiplexerstufen (m) um Shifts von 0 bis n-1 Stellen realisieren zu
--	koennen. Es muss gelten: ???
--------------------------------------------------------------------------------
	generic (OPERAND_WIDTH : integer := 4;	
			 SHIFTER_DEPTH : integer := 2
	 );
	port ( 	OPERAND 	: in std_logic_vector(OPERAND_WIDTH-1 downto 0);	
    		MUX_CTRL 	: in std_logic_vector(1 downto 0);
    		AMOUNT 		: in std_logic_vector(SHIFTER_DEPTH-1 downto 0);	
    		ARITH_SHIFT : in std_logic; 
    		C_IN 		: in std_logic;
           	DATA_OUT 	: out std_logic_vector(OPERAND_WIDTH-1 downto 0);	
    		C_OUT 		: out std_logic
	);
end entity ArmBarrelShifter;

architecture structure of ArmBarrelShifter is

type tabelle is array(SHIFTER_DEPTH downto 0) of std_logic_vector(OPERAND_WIDTH -1 downto 0);
signal stufe: tabelle;
signal null: std_logic_vector(OPERAND_WIDTH-1 downto 0) := (others => '0');
signal activated_arith : std_logic_vector(OPERAND_WIDTH-1 downto 0);
type cout_array is array(SHIFTER_DEPTH downto 0) of std_logic;
signal carry_out : cout_array;
	
begin
activated_arith <= (others => OPERAND(OPERAND_WIDTH-1));
stufe(0) <= OPERAND;

--verschiebung 1 bit

stufe(1) <=  stufe(0)(OPERAND_WIDTH-2 downto 0) & null(0 downto 0) when MUX_CTRL = "01" and AMOUNT(0) = '1' else                              --nach links verschieben
         null(0 downto 0) & stufe(0)(OPERAND_WIDTH-1 downto 1) when MUX_CTRL = "10" and ARITH_SHIFT = '0' and AMOUNT(0) = '1' else            --nach rechts verschieben
         activated_arith(0 downto 0) & stufe(0)(OPERAND_WIDTH-1 downto 1) when MUX_CTRL = "10" and ARITH_SHIFT = '1' and AMOUNT(0) = '1' else   --nach rechts arith verschieben
         stufe(0)(0 downto 0) & stufe(0)(OPERAND_WIDTH-1 downto 1) when  MUX_CTRL = "11" and AMOUNT(0) = '1' else                             -- Rechtsrotation
         stufe(0); --MUX_CTRL = "00"                                                                                                          -- Kein Funktion

carry_out(0) <= temp(0)(OPERAND_WIDTH-1) when MUX_CTRL = "01" and AMOUNT(0) = '1' else
                temp(0)(0) when MUX_CTRL = "10" and AMOUNT(0) = '1' else
				temp(0)(0) when MUX_CTRL = "11" and AMOUNT(0) = '1' else
				'0';
C_OUT <=carry_out;				
				
              



--verschiebung 2 bits

stufe(2) <=  stufe(1)(OPERAND_WIDTH-2 downto 0) & null(0 downto 0) when MUX_CTRL = "01" and AMOUNT(1) = '1' else                               --nach links verschieben
         null(0 downto 0) & stufe(1)(OPERAND_WIDTH-1 downto 1) when MUX_CTRL = "10" and ARITH_SHIFT = '0' and AMOUNT(1) = '1' else             --nach rechts verschieben
         activated_arith(0 downto 0) & stufe(1)(OPERAND_WIDTH-1 downto 1) when MUX_CTRL = "10" and ARITH_SHIFT = '1' and AMOUNT(1) = '1' else   --nach rechts arith verschieben
         stufe(1)(0 downto 0) & stufe(1)(OPERAND_WIDTH-1 downto 1) when MUX_CTRL = "11" and AMOUNT(1) = '1' else                               -- Rechtsrotation
         stufe(1);                                                                                                                             -- Kein Funktion

carry_out(0) <= temp(0)(OPERAND_WIDTH-2) when MUX_CTRL = "01" and AMOUNT(0) = '1' else
                temp(0)(0) when MUX_CTRL = "10" and AMOUNT(0) = '1' else
				temp(0)(0) when MUX_CTRL = "11" and AMOUNT(0) = '1' else
				'0';
carry_out(1) <= temp(0)(OPERAND_WIDTH-1) when MUX_CTRL = "01" and AMOUNT(0) = '1' else
                temp(0)(1) when MUX_CTRL = "10" and AMOUNT(0) = '1' else
				temp(0)(1) when MUX_CTRL = "11" and AMOUNT(0) = '1' else
				'0';
C_OUT <=carry_out;	

end architecture structure;

