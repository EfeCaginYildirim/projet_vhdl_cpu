-- Modelisation  8085

library ieee;
use ieee.std_logic_1164.all;

-- package pour la definition de types
package mypack is
	subtype octet is std_logic_vector (7 DOWNTO 0);
	subtype long_octet is std_logic_vector (15 DOWNTO 0);
	type array_octet is array(natural range<>) of octet;
	type array_long_octet is array(natural range<>) of long_octet;
end mypack;


library ieee;
use ieee.std_logic_1164.all;

-- Déclaration des retards
package delay_cpu_pack is
	constant imp_mot : std_logic_vector(15 downto 0) := ('Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z');
	constant tAL : time := 25 ns;
	constant tLA : time := 25 ns;
	constant tAC : time := 60 ns;
	constant tCC_RD : time := 20 ns;
	constant tCA : time := 30 ns;
	constant tCL : time := 12 ns;
	constant tWD : time := 30 ns;
end delay_cpu_pack;

library ieee;
use ieee.std_logic_1164.all;
use work.mypack.all;
package cpu_archi_pack is
	constant adr_rom : long_octet := X"0000"; 	
	constant adr_ram1 : long_octet := X"8000"; 
	constant adr_ram2 : long_octet := X"4002"; 
	constant adr_ram3 : long_octet := X"C000"; 

-- DECLARATION DES INSTRUCTIONS
-- Premiere serie liee aux passages des données
-- charge paire registres BC vers A et registre Temp
	constant LDAIX_BC : octet := X"01";
-- charge B vers A 
	constant LDAX_B : octet := X"2A";
-- charge B vers Temp 
	constant LDIX_B : octet := X"20";
-- sauvegarde A dans B 
	constant STAX_B : octet := X"02";
-- Initialise B avec une valeur --> necessite 1 octet de donnée a suivre
	constant Init_B : octet := X"13";
-- Met valeur registre B dans C
	constant MOV_B_C : octet := X"70";
-- Met valeur registre C dans B
	constant MOV_C_B : octet := X"71";
-- Met valeur registre B dans memoire -> necessite 2 octets d'adresse à suivre
	constant MOVM_B_M : octet := X"76";
-- Met valeur registre C dans memoire -> necessite 2 octets d'adresse à suivre
	constant MOVM_C_M : octet := X"77";
-- Met valeur de mémoire dans B  -> necessite 2 octets d'adresse à suivre
	constant MOVM_M_B : octet := X"7E";	
-- Met valeur de mémoire dans C  -> necessite 2 octets d'adresse à suivre
	constant MOVM_M_C : octet := X"7F";	
-- saut inconditionnel  -> necessite 2 octets d'adresse à suivre
	constant JMP : octet := X"C3";	
-- Instruction pas d'operation
	constant NOP : octet := X"FF";	

-- Seconde serie liee aux traitements dans l'ALU.
-- Incremente registres B et C
	constant INC_BC : octet := X"03";
-- Decremente registres B et C
	constant DEC_BC : octet := X"0B";
-- additionne A et Temp avec resultat en C
	constant ADX_A_I : octet := X"80";
-- additionne Temp a A et avec resultat uniquement en A
	constant ADDA_I : octet := X"81";
-- Soustrait Temp a A et  avec resultat en C
	constant SBX_A_I : octet := X"82";
-- additionne Temp a A et avec resultat uniquement en A
	constant SUBA_I : octet := X"83";
-- ET logique entre A et Temp avec resultat en C	
	constant AND_A_I : octet := X"84";
-- OU logique entre A et Temp avec resultat en C	
	constant OR_A_I : octet := X"85";
-- OU EXCLUSIF logique entre A et Temp avec resultat en C	
	constant XOR_A_I : octet := X"86";

-- Declaration du premier programme
-- Permet la validation de la premiere serie de jeux d'instructions
-- En final doit contenir la valeur AA en Ram3, et reboucle en 00
	
Constant Program_test1 : array_octet(127 downto 0) := (	0 => Init_B, 1 => X"AA", -- Init de B a AA								
							2 => LDAX_B, -- on charge A avec B
							3 => MOVM_B_M, 4 => adr_ram1(7 DOWNTO 0), 5 => adr_ram1(15 downto 8), -- met B dans Ram 1
							6 => MOVM_M_C, 7 => adr_ram1(7 DOWNTO 0), 8 => adr_ram1(15 downto 8), -- met dans C valeur de ram1 --> retrouve AA.
							9 => JMP, 10 => X"40", 11 => X"00", -- saut a l'adresse 64
							64 => MOVM_M_B, 65 => adr_ram2(7 DOWNTO 0), 66 => adr_ram2(15 downto 8), -- met dans B valeur de ram3 adresse 0.
							67 => MOV_C_B, -- met valeur C dans B
							68 => LDAIX_BC, -- charge Accu et Temp avec B C
							69 => MOV_B_C, -- met valeur B dans C
							70 => LDAX_B, -- met valeur A dans B
							71 => MOV_B_C, -- met valeur B dans C
							72 => MOVM_C_M, 73 => adr_ram3(7 DOWNTO 0), 74 => adr_ram3(15 downto 8), -- met valeur C dans ram1 adresse 0
							75 => JMP, 76 => X"00", 77 => X"00", -- saut a l'adresse 0
							others => NOP);



-- Declaration du second programme
-- Permet la validation de la seconde serie de jeux d'instructions
-- En final doit contenir la valeur AA en Ram3, et reboucle en 00
-- valeurs attendues en ram1 (0 : "00", 1 : "B0", 2 : "FF", 3 : "FF", 4 : "FA", 5 : "EB", 6 : "03", 7 : "FF", 8 : "FC")
	
Constant Program_test2 : array_octet(127 downto 0) := (	0 => Init_B, 1 => X"FE", -- Initialise B
							2 => MOV_B_C, -- met valeur B dans C
							3 => Init_B, 4 => X"AF", -- Initialise B
							5 => INC_BC, -- Incremente B et C simultanément avec B comme MSB
							6 => INC_BC, -- Incremente B et C simultanément avec B comme MSB
							7 => MOVM_C_M, 8 => X"00", 9 => X"80", -- sauvegarde C en ram1 adresse 0
							10 => MOVM_B_M, 11 => X"01", 12 => X"80", -- sauvegarde B en ram1 adresse 1
							13 => Init_B, 14 => X"01", -- Initialise B
							15 => MOV_B_C, -- met valeur B dans C
							16 => Init_B, 17 => X"00", -- Initialise B
							18 => DEC_BC, -- decremente B et C simultanément avec B comme MSB
							19 => DEC_BC, -- decremente B et C simultanément avec B comme MSB
							20 => MOVM_C_M, 21 => X"02", 22 => X"80", -- sauvegarde C en ram1 adresse 2
							23 => MOVM_B_M, 24 => X"03", 25 => X"80", -- sauvegarde B en ram1 adresse 3
							26 => Init_B, 27 => X"05", -- Initialise B
							28 => MOV_B_C, -- met valeur B dans C
							29 => Init_B, 30 => X"F0", -- Initialise B
							31 => LDAIX_BC, -- charge Accu et Temp avec B C
							32 => ADDA_I, -- additionne Temp a Accu
							33 => ADX_A_I, -- additionne Temp et Accu resultat dans C
							34 => MOVM_C_M, 35 => X"04", 36 => X"80", -- sauvegarde C en ram1 adresse 4
							37 => SUBA_I, -- soustrait Temp a Accu
							38 => SBX_A_I, -- soustrait Temp et Accu resultat dans C
							39 => MOVM_C_M, 40 => X"05", 41 => X"80", -- sauvegarde C en ram1 adresse 5
							42 => Init_B, 43 => X"AB", -- Initialise B
							44 => MOV_B_C, -- met valeur B dans C
							45 => Init_B, 46 => X"57", -- Initialise B
							47 => LDAIX_BC, -- charge Accu et Temp avec B C
							48 => AND_A_I, -- AND entre Accu et Temp
							49 => MOVM_C_M, 50 => X"06", 51 => X"80", -- sauvegarde C en ram1 adresse 6
							52 => OR_A_I, -- OR entre Accu et Temp
							53 => MOVM_C_M, 54 => X"07", 55 => X"80", -- sauvegarde C en ram1 adresse 7
							56 => XOR_A_I, -- XOR entre Accu et Temp
							57 => MOVM_C_M, 58 => X"08", 59 => X"80", -- sauvegarde C en ram1 adresse 8
							60 => JMP, 61 => X"00", 62 => X"00", -- saut a l'adresse 0						
							others => NOP);


-- saut si Z = 1 -> necessite 2 octets d'adresse a suivre
	constant JZ : octet := X"CA";

-- Programme de test de JZ
-- valeurs attendues en ram1 (0 : "05", 1 : "22", 2 : "02" puis "01" puis "00", 3 : "33")
-- "EE" en ram1 = mauvais saut

Constant Program_test3 : array_octet(127 downto 0) := (
						-- saut non pris
							0 => Init_B, 1 => X"05", -- B = 05
							2 => MOV_B_C, -- C = 05
							3 => Init_B, 4 => X"0A", -- B = 0A
							5 => LDAIX_BC, -- Accu = 0A, Temp = 05
							6 => SBX_A_I, -- C = 05, Z = 0
							7 => JZ, 8 => X"70", 9 => X"00", -- pas de saut
							10 => MOVM_C_M, 11 => X"00", 12 => X"80", -- sauvegarde C (05) en ram1 adresse 0
						-- saut pris
							13 => Init_B, 14 => X"05", -- B = 05
							15 => LDAIX_BC, -- Accu = 05, Temp = 05
							16 => SBX_A_I, -- C = 00, Z = 1
							17 => JZ, 18 => X"30", 19 => X"00", -- saut en 48
							20 => Init_B, 21 => X"EE", -- non execute
							22 => MOVM_B_M, 23 => X"01", 24 => X"80", -- non execute
							25 => JMP, 26 => X"00", 27 => X"00",
						-- 48
							48 => Init_B, 49 => X"22", -- B = 22
							50 => MOVM_B_M, 51 => X"01", 52 => X"80", -- sauvegarde B (22) en ram1 adresse 1
						-- boucle de 3 a 0
							53 => Init_B, 54 => X"01", -- B = 01
							55 => LDIX_B, -- Temp = 01
							56 => Init_B, 57 => X"03", -- B = 03
							58 => LDAX_B, -- Accu = 03
							59 => SUBA_I, -- Accu = Accu - 1
							60 => STAX_B, -- B = Accu
							61 => MOVM_B_M, 62 => X"02", 63 => X"80", -- sauvegarde Accu en ram1 adresse 2
							64 => JZ, 65 => X"48", 66 => X"00", -- fin de boucle si 0
							67 => JMP, 68 => X"3B", 69 => X"00", -- retour en 59
						-- 72
							72 => Init_B, 73 => X"33", -- B = 33
							74 => MOVM_B_M, 75 => X"03", 76 => X"80", -- sauvegarde B (33) en ram1 adresse 3
							77 => JMP, 78 => X"00", 79 => X"00", -- saut a l'adresse 0
						-- 112 : erreur
							112 => Init_B, 113 => X"EE", -- B = EE
							114 => MOVM_B_M, 115 => X"00", 116 => X"80", -- EE en ram1 adresse 0
							117 => JMP, 118 => X"00", 119 => X"00",
							others => NOP);


end cpu_archi_pack;	

-- ALU
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mypack.all;

package ALUpack is
	TYPE alu_op IS (op_add, op_sub, op_and, op_or, op_xor);

	FUNCTION alu (op : alu_op; a, b : octet) RETURN octet;

	-- '1' si res = 0
	FUNCTION flag_zero (res : octet) RETURN std_logic;
end ALUpack;

package body ALUpack is

	FUNCTION alu (op : alu_op; a, b : octet) RETURN octet IS
		VARIABLE res : octet;
	BEGIN
		CASE op IS
			WHEN op_add => res := std_logic_vector(unsigned(a) + unsigned(b));
			WHEN op_sub => res := std_logic_vector(unsigned(a) - unsigned(b));
			WHEN op_and => res := a AND b;
			WHEN op_or  => res := a OR b;
			WHEN op_xor => res := a XOR b;
		END CASE;
		RETURN res;
	END alu;

	FUNCTION flag_zero (res : octet) RETURN std_logic IS
	BEGIN
		IF res = X"00" THEN
			RETURN '1';
		ELSE
			RETURN '0';
		END IF;
	END flag_zero;

end ALUpack;


-- Description des fonctions de cycles lecture et écriture
library ieee;
use ieee.std_logic_1164.all;
use work.delay_cpu_pack.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.cpu_archi_pack.all;

package CPUpack is
	CONSTANT imp_octet : std_logic_vector (7 downto 0) := (others =>'Z');
     
	PROCEDURE CycleRead(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    SIGNAL AD : INOUT std_logic_vector (7 downto 0); VARIABLE Data_Ram : OUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

    
	PROCEDURE CycleWrite(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    VARIABLE Data_Ram : IN std_logic_vector (7 downto 0); SIGNAL AD : INOUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

	PROCEDURE Fetch(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			SIGNAL INSTR: out octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

	

	PROCEDURE Attente(SIGNAL clk : IN std_logic; CONSTANT nb_cycles : IN natural);

	PROCEDURE Decode(SIGNAL clk : IN std_logic);

-- lecture de l'octet suivant l'instruction
	PROCEDURE Lire_donnee(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			VARIABLE Donnee : OUT octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

-- lecture des 2 octets d'adresse suivant l'instruction
	PROCEDURE Lire_adresse(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			VARIABLE Adr_op : OUT long_octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic);


end CPUpack;

package body CPUpack is
	PROCEDURE CycleRead(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    SIGNAL AD : INOUT std_logic_vector (7 downto 0); VARIABLE Data_Ram : OUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		alias adr_haut : std_logic_vector (7 downto 0) is Adr_in(15 downto 8);
		alias adr_bas : std_logic_vector (7 downto 0) is Adr_in (7 downto 0);
	begin
		WR <= '0';
		IO_M <= IM;
		A <= adr_haut;
		AD <= adr_bas, imp_octet after tAL + tLA;
		ALE <= '0', '1' after tAL;
		RD <= '0';
-- front montant de T1
		wait on clk until clk='1';

-- front montant de T2
		wait on clk until clk='1';

-- generation de temps d'attente
		while READY = '1' loop
			wait on clk until clk = '1';
		end loop;

-- front descendant de T2
		wait on clk until clk ='0';
		ALE <= '0' after tCC_RD;
		RD <= '1' after tCC_RD + tCL;

-- -- front montant de T3
		wait on clk until clk='1';
		Data_Ram := AD;
		RD <= '0' after tCC_RD;
		
-- front descendant de T3
		wait on clk until clk='0';
-- Mise en haute impedance des sorties et entrees/sorties
		RD <= 'Z'; 
		WR <= 'Z';
		IO_M <= 'Z';
		ALE <= 'Z';
		A <= imp_octet;
	end CycleRead;


	PROCEDURE CycleWrite(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    VARIABLE Data_Ram : IN std_logic_vector (7 downto 0); SIGNAL AD : INOUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		alias adr_haut : std_logic_vector (7 downto 0) is Adr_in(15 downto 8);
		alias adr_bas : std_logic_vector (7 downto 0) is Adr_in (7 downto 0);
	begin
		RD <= '0';
		IO_M <= IM;
		A <= adr_haut;
		AD <= adr_bas, Data_Ram after tAL + tLA;
		ALE <= '0', '1' after tAL;
		WR <= '0';
-- front montant de T1
		wait on clk until clk='1';

-- front montant de T2
		wait on clk until clk='1';

-- generation de temps d'attente
		while READY = '1' loop
			wait on clk until clk = '1';
		end loop;

-- front descendant de T2
		wait on clk until clk ='0';
--		WR <= '1' after tCC_RD;
		ALE <= '0' after tCC_RD;
		WR <= '1' after tCC_RD + tCL;
-- -- front montant de T3
		wait on clk until clk='1';
		WR <= '0' after tCC_RD;
		
-- front descendant de T3
		wait on clk until clk='0';
-- Mise en haute impedance des sorties et entrees/sorties
		RD <= 'Z'; 
		WR <= 'Z';
		IO_M <= 'Z';
		ALE <= 'Z';
		A <= imp_octet;
		AD <= imp_octet;
	end CycleWrite;

-- Procedure de FETch
	PROCEDURE Fetch(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			SIGNAL INSTR: out octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		variable Adr_in : long_octet;
		variable Data_ram : octet;
	begin
		Adr_in := ADR_CP;
		CycleRead(clk, READY , IM, Adr_in, AD, Data_Ram, A, WR, ALE, RD, IO_M);
		INSTR <= Data_ram;
		ADR_CP <= Std_logic_vector(Unsigned(ADR_CP) + 1);
	end Fetch;

	

-- Procedure d'attente
	PROCEDURE Attente(SIGNAL clk : IN std_logic; CONSTANT nb_cycles : IN natural) is
	begin
		for i in 1 to nb_cycles loop
			wait on clk until clk='1';
		end loop;
	end Attente;

-- Procedure de Decode : retard de 2 cycles
	PROCEDURE Decode(SIGNAL clk : IN std_logic) is
	begin
		Attente(clk, 2);
	end Decode;

-- Procedure de lecture d'une donnee
	PROCEDURE Lire_donnee(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			VARIABLE Donnee : OUT octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		variable Adr_in : long_octet;
	begin
		Adr_in := ADR_CP;
		CycleRead(clk, READY , IM, Adr_in, AD, Donnee, A, WR, ALE, RD, IO_M);
		ADR_CP <= Std_logic_vector(Unsigned(ADR_CP) + 1);
	end Lire_donnee;

-- Procedure de lecture d'une adresse (poids faibles puis poids forts)
	PROCEDURE Lire_adresse(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			VARIABLE Adr_op : OUT long_octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		variable Adr_in : long_octet;
		variable Octet_lu : octet;
	begin
		Adr_in := ADR_CP;
		CycleRead(clk, READY , IM, Adr_in, AD, Octet_lu, A, WR, ALE, RD, IO_M);
		Adr_op(7 downto 0) := Octet_lu;
		Adr_in := Std_logic_vector(Unsigned(ADR_CP) + 1);
		CycleRead(clk, READY , IM, Adr_in, AD, Octet_lu, A, WR, ALE, RD, IO_M);
		Adr_op(15 downto 8) := Octet_lu;
		ADR_CP <= Std_logic_vector(Unsigned(ADR_CP) + 2);
	end Lire_adresse;


end CPUpack;



library ieee;
use ieee.std_logic_1164.all;
use work.CPUpack.all;
use work.delay_cpu_pack.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.cpu_archi_pack.all;
use work.ALUpack.all;

entity CPU_archi is
	port (clk, READY : IN std_logic; AD : INOUT std_logic_vector (7 downto 0); A: out std_logic_vector (7 downto 0); WR,ALE, RD, IO_M : OUT std_logic);
end CPU_archi;

architecture read_write_arch of CPU_archi is
		signal Data_R : octet:= X"FF";
-- declaration des registres d'adresse
		signal CP, Adr_latch : long_octet := X"0000";
-- declaration des registres de données
		signal B, C, Temp, Accu, RI  : octet := X"00";
-- sortie ALU et flag Z
		signal Sortie_ALU : octet := X"00";
		signal Flag_Z : std_logic := '0';
		TYPE CPU_state_type IS (Fetch, Decode, Execute);
		signal CPU_state : CPU_state_type;

begin
	
	process 
	
		
		variable Adr_in : std_logic_vector(15 downto 0):= "0000000000000000"; 
		variable Data_Ram: std_logic_vector(7 downto 0):= X"FF"; 
		variable IO: std_logic := '0'; 
		variable Adr_op : long_octet;
		variable Paire_BC : long_octet;
		variable Op : alu_op;
		variable Res : octet;
		
	begin
 
-- on realise un FETCH
	
		ALE <= '0';
		RD <= '0';
		
		Adr_in := adr_rom; IO := '0';
		CPU_state <= Fetch;
		Fetch(clk, READY , IO, CP, AD, RI, A, WR, ALE, RD, IO_M);

-- DECODE
		CPU_state <= Decode;
		Decode(clk);

-- EXECUTE
		CPU_state <= Execute;

		case RI is

		-- partie 1
		when LDAIX_BC =>
			Accu <= B;
			Temp <= C;

		when LDAX_B =>
			Accu <= B;

		when LDIX_B =>
			Temp <= B;

		when STAX_B =>
			B <= Accu;

		when MOV_B_C =>
			C <= B;

		when MOV_C_B =>
			B <= C;

		when Init_B =>
			Lire_donnee(clk, READY, IO, CP, AD, Data_Ram, A, WR, ALE, RD, IO_M);
			B <= Data_Ram;
			Data_R <= Data_Ram;

		when MOVM_B_M =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			Data_Ram := B;
			CycleWrite(clk, READY, IO, Adr_op, Data_Ram, AD, A, WR, ALE, RD, IO_M);

		when MOVM_C_M =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			Data_Ram := C;
			CycleWrite(clk, READY, IO, Adr_op, Data_Ram, AD, A, WR, ALE, RD, IO_M);

		when MOVM_M_B =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			CycleRead(clk, READY, IO, Adr_op, AD, Data_Ram, A, WR, ALE, RD, IO_M);
			B <= Data_Ram;
			Data_R <= Data_Ram;

		when MOVM_M_C =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			CycleRead(clk, READY, IO, Adr_op, AD, Data_Ram, A, WR, ALE, RD, IO_M);
			C <= Data_Ram;
			Data_R <= Data_Ram;

		when JMP =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			CP <= Adr_op;

		-- partie 2
		-- B = poids forts
		when INC_BC | DEC_BC =>
			Paire_BC := B & C;
			if RI = INC_BC then
				Paire_BC := std_logic_vector(unsigned(Paire_BC) + 1);
			else
				Paire_BC := std_logic_vector(unsigned(Paire_BC) - 1);
			end if;
			B <= Paire_BC(15 downto 8);
			C <= Paire_BC(7 downto 0);

		-- resultat dans C sauf ADDA_I et SUBA_I
		when ADX_A_I | ADDA_I | SBX_A_I | SUBA_I | AND_A_I | OR_A_I | XOR_A_I =>
			case RI is
				when ADX_A_I | ADDA_I => Op := op_add;
				when SBX_A_I | SUBA_I => Op := op_sub;
				when AND_A_I          => Op := op_and;
				when OR_A_I           => Op := op_or;
				when others           => Op := op_xor;
			end case;
			Res := alu(Op, Accu, Temp);
			Sortie_ALU <= Res;
			Flag_Z <= flag_zero(Res);
			Attente(clk, 1);
			if RI = ADDA_I or RI = SUBA_I then
				Accu <= Sortie_ALU;
			else
				C <= Sortie_ALU;
			end if;

		-- partie 3
		when JZ =>
			Lire_adresse(clk, READY, IO, CP, AD, Adr_op, A, WR, ALE, RD, IO_M);
			if Flag_Z = '1' then
				CP <= Adr_op;
			end if;

		-- NOP
		when others =>
			null;

		end case;

-- latence minimum de l'execution
		Attente(clk, 2);

	end process;
end read_write_arch;
