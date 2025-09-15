--------------------------------------------------------------------------------
--	Schaltung fuer das Zaehlen von Einsen in einem 16-Bit-Vektor, realisiert
-- 	als Baum von Addierern.
--------------------------------------------------------------------------------
--	Datum:		??.??.2013
--	Version:	?.??
--------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ArmRegisterBitAdder is
	Port (
		RBA_REGLIST 	: in  std_logic_vector(15 downto 0);
		RBA_NR_OF_REGS 	: out  std_logic_vector(4 downto 0)
	);
end entity ArmRegisterBitAdder;

architecture structure of ArmRegisterBitAdder is

signal add_final : unsigned ( 4 downto 0 ) ; 
signal bit8_add_t1 , bit8_add_t2 : unsigned (3 downto 0 ) ; 
signal bit4_add_t1,bit4_add_t2:  unsigned (2 downto 0 ) ; 
signal bit4_add_t3, bit4_add_t4: unsigned ( 2 downto 0 ) ; 
signal bit2_add_t0,bit2_add_t1,bit2_add_t2,bit2_add_t3: unsigned (1 downto 0);
signal bit2_add_t4,bit2_add_t5,bit2_add_t6,bit2_add_t7: unsigned (1 downto 0);
constant  zero: std_logic:= '0' ; 
signal rba_reg : unsigned ( 15 downto 0) ; 

begin 
rba_reg<= unsigned (RBA_REGLIST) ; 
--HA
bit2_add_t0<= (zero  & rba_reg(0)) + (zero & rba_reg(1)) ; 
bit2_add_t1 <= (zero  & rba_reg(2)) + (zero & rba_reg(3)) ; 
bit2_add_t2 <= (zero  & rba_reg(4)) + (zero & rba_reg(5)) ; 
bit2_add_t3<= (zero  & rba_reg(6)) + (zero & rba_reg(7)) ; 
bit2_add_t4<= (zero  & rba_reg(8)) + (zero & rba_reg(9)) ; 
bit2_add_t5 <= (zero  & rba_reg(10)) + (zero & rba_reg(11)) ; 
bit2_add_t6<= (zero  & rba_reg(12)) + (zero & rba_reg(13)) ; 
bit2_add_t7 <= (zero  & rba_reg(14)) + (zero & rba_reg(15)) ; 

bit4_add_t4<= (zero & bit2_add_t6)+ ( zero & bit2_add_t7);
--2 bit add to 3 bit 
bit4_add_t3<= (zero & bit2_add_t4)+ ( zero & bit2_add_t5);
bit4_add_t2<= (zero & bit2_add_t2)+ ( zero & bit2_add_t3);
bit4_add_t1<= (zero & bit2_add_t0)+ ( zero & bit2_add_t1);

--bit4_add_t3<= (zero & bit2_add_t4)+ ( zero & bit2_add_t5);
--3 bit to 4 bits add 
bit8_add_t1<= (zero & bit4_add_t1) + ( zero & bit4_add_t2) ; 
bit8_add_t2<= ( zero & bit4_add_t3) + ( zero & bit4_add_t4) ; 
-- 4 bit to 5 bit add 
add_final<= (zero & bit8_add_t1) + ( zero & bit8_add_t2) ;

RBA_NR_OF_REGS<= std_logic_vector(add_final);








end architecture structure;
