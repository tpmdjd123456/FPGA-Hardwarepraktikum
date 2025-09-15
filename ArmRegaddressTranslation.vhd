------------------------------------------------------------------------------
--	Paket fuer die Funktionen zur die Abbildung von ARM-Registeradressen
-- 	auf Adressen des physischen Registerspeichers (5-Bit-Adressen)
------------------------------------------------------------------------------
--	Datum:		05.11.2013
--	Version:	0.1
------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
library work;
use work.ArmTypes.all;
use ieee.numeric_std.all;


package ArmRegaddressTranslation is
  
	function get_internal_address(
		EXT_ADDRESS: std_logic_vector(3 downto 0); 
		THIS_MODE: std_logic_vector(4 downto 0); 
		USER_BIT : std_logic) 
	return std_logic_vector;

end package ArmRegaddressTranslation;

package body ArmRegAddressTranslation is

function get_internal_address(
	EXT_ADDRESS: std_logic_vector(3 downto 0);
	THIS_MODE: std_logic_vector(4 downto 0); 
	USER_BIT : std_logic) 
	return std_logic_vector 
is

--------------------------------------------------------------------------------		
--	Raum fuer lokale Variablen innerhalb der Funktion
--------------------------------------------------------------------------------

variable concatiere_ADDRESS: std_logic_vector(4 downto 0);
variable physiche_Adresse: std_logic_vector(4 downto 0);
variable Inv_Adress:  std_logic_vector(4 downto 0) := (others=>'0');


	begin
--------------------------------------------------------------------------------		
--	Functionscode
--------------------------------------------------------------------------------	
concatiere_ADDRESS := '0' &  EXT_ADDRESS;
if USER_BIT = '1' then
    physiche_Adresse:= concatiere_ADDRESS; 

 else
          case THIS_MODE is
            when ABORT =>
             case EXT_ADDRESS is
                    when R14 | R13 =>
                        physiche_Adresse := std_logic_vector(unsigned(concatiere_ADDRESS) + 14);
                    when others =>
                        physiche_Adresse := concatiere_ADDRESS;
                end case;
            when IRQ =>
               case EXT_ADDRESS is
    when R14 | R13 =>
        physiche_Adresse := std_logic_vector(unsigned(concatiere_ADDRESS) + 10);
    when others =>
        physiche_Adresse := concatiere_ADDRESS;
end case;
                  when FIQ =>
                case EXT_ADDRESS is
    when R8 | R9 | R10 | R11 | R12 | R13 | R14 =>
        physiche_Adresse := std_logic_vector(unsigned(concatiere_ADDRESS) + 8);
    when others =>
        physiche_Adresse := concatiere_ADDRESS;
end case;
            when SUPERVISOR =>
               case EXT_ADDRESS is
    when R14 | R13 =>
        physiche_Adresse := std_logic_vector(unsigned(concatiere_ADDRESS) + 12);
    when others =>
        physiche_Adresse := concatiere_ADDRESS;
end case;
            when UNDEFINED =>
              case EXT_ADDRESS is
    when R14 | R13 =>
        physiche_Adresse := std_logic_vector(unsigned(concatiere_ADDRESS) + 16);
    when others =>
        physiche_Adresse := concatiere_ADDRESS;
end case;
          
            when SYSTEM =>
                physiche_Adresse := concatiere_ADDRESS;
                
              when USER =>
                physiche_Adresse := concatiere_ADDRESS;
            when others =>
                physiche_Adresse := Inv_Adress;
        end case;
    end if;

    if EXT_ADDRESS = R15 then
        physiche_Adresse := concatiere_ADDRESS;
    end if;

    return std_logic_vector  (physiche_Adresse);
		

end function get_internal_address;	
	 
end package body ArmRegAddressTranslation;

