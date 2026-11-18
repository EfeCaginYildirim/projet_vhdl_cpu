
-- entite de test pour aller lire les donnees en rom et les ecrire en ram
-- programme : 1, 2 ou 3
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity test_archi_base is
	generic (programme : natural := 1);
end test_archi_base;

architecture arch_test of test_archi_base is

	component gene_clock
		generic (half_period : time := 100 ns);
		port (clock : out std_logic);
	end component;
	FOR ALL : gene_clock USE ENTITY work.gene_clock(arch_clock);

	component rom
		generic (programme : natural := 1);
		port (cs, oe : in std_logic; addr : in std_logic_vector (6 downto 0);
			data: out std_logic_vector(7 downto 0));
	end component;
	FOR ALL : rom USE ENTITY work.rom(arch_rom);

	component ram is
		port (cs, rd, wr : in std_logic; addr : in std_logic_vector (5 downto 0);
		data: inout std_logic_vector(7 downto 0));
	end component;
	FOR ALL : ram USE ENTITY work.ram(arch_ram);

	component decoder_base is
		port ( adr : in std_logic_vector(1 downto 0);
		csrom, csram1, csram2, csram3 : out std_logic);
	end component;
	FOR ALL : decoder_base USE ENTITY work.decoder_base(arch_decod);

	COMPONENT Dflipflop is
		port( clk : in std_logic; addrin : in std_logic_vector(7 downto 0); addrout : out std_logic_vector(7 downto 0));
	end COMPONENT;
	FOR ALL : Dflipflop USE ENTITY work.Dflipflop(arch_reg);

	component CPU_archi
		port (clk, READY : IN std_logic; AD : INOUT std_logic_vector (7 downto 0);
			A: out std_logic_vector (7 downto 0); WR,ALE, RD, IO_M : OUT std_logic);
	end component;
	FOR ALL : CPU_archi USE ENTITY work.CPU_archi(read_write_arch);

	signal clk, csrom, csram1, csram2, csram3, rd, wr, ale, ready, IO_M : std_logic := 'Z';
	signal D : std_logic_vector (7 downto 0) := (others => 'Z');
	signal Adr_buf : std_logic_vector(15 downto 0) := (others => 'Z');

	-- ecritures attendues en RAM
	TYPE t_ecriture IS RECORD
		adr : std_logic_vector(15 downto 0);
		val : std_logic_vector(7 downto 0);
	END RECORD;
	TYPE t_tab_ecritures IS ARRAY (natural RANGE <>) OF t_ecriture;

	CONSTANT attendu_1 : t_tab_ecritures(0 TO 1) :=
		((X"8000", X"AA"), (X"C000", X"AA"));

	CONSTANT attendu_2 : t_tab_ecritures(0 TO 8) :=
		((X"8000", X"00"), (X"8001", X"B0"), (X"8002", X"FF"),
		 (X"8003", X"FF"), (X"8004", X"FA"), (X"8005", X"EB"),
		 (X"8006", X"03"), (X"8007", X"FF"), (X"8008", X"FC"));

	CONSTANT attendu_3 : t_tab_ecritures(0 TO 5) :=
		((X"8000", X"05"), (X"8001", X"22"), (X"8002", X"02"),
		 (X"8002", X"01"), (X"8002", X"00"), (X"8003", X"33"));

	FUNCTION nb_attendu (prog : natural) RETURN natural IS
	BEGIN
		CASE prog IS
			WHEN 1      => RETURN attendu_1'length;
			WHEN 2      => RETURN attendu_2'length;
			WHEN OTHERS => RETURN attendu_3'length;
		END CASE;
	END nb_attendu;

	FUNCTION attendu (prog, k : natural) RETURN t_ecriture IS
	BEGIN
		CASE prog IS
			WHEN 1      => RETURN attendu_1(k);
			WHEN 2      => RETURN attendu_2(k);
			WHEN OTHERS => RETURN attendu_3(k);
		END CASE;
	END attendu;

	-- affichage en hexadecimal
	FUNCTION hex (v : std_logic_vector) RETURN string IS
		CONSTANT chiffres : string(1 TO 16) := "0123456789ABCDEF";
		VARIABLE vv  : std_logic_vector(v'length-1 DOWNTO 0) := v;
		VARIABLE res : string(1 TO v'length/4);
		VARIABLE quartet : std_logic_vector(3 DOWNTO 0);
	BEGIN
		FOR i IN res'range LOOP
			quartet := vv(v'length-4*(i-1)-1 DOWNTO v'length-4*i);
			IF is_x(quartet) THEN
				res(i) := 'X';
			ELSE
				res(i) := chiffres(to_integer(unsigned(quartet)) + 1);
			END IF;
		END LOOP;
		RETURN res;
	END hex;


	begin
		ready <= '0';

		AD_CPU_LSB : Dflipflop
		PORT MAP( ale, D, Adr_buf(7 DOWNTO 0));

		ram1 : ram
			PORT MAP (csram1, RD, WR, Adr_buf(5 DOWNTO 0), D);

		ram2 : ram
			PORT MAP (csram2, RD, WR, Adr_buf(5 DOWNTO 0), D);

		ram3 : ram
			PORT MAP (csram3, RD, WR, Adr_buf(5 DOWNTO 0), D);

		rom1 : rom
			GENERIC MAP (programme => programme)
			PORT MAP (csrom, RD, Adr_buf(6 DOWNTO 0), D);

		decod : decoder_base
			PORT MAP ( Adr_buf(15 downto 14), csrom, csram1, csram2, csram3);

		processeur : CPU_archi
			port map (clk, ready, D, Adr_buf(15 DOWNTO 8), wr, ale, rd, IO_M);

		gene_h : gene_clock
			port map (clk);

	-- verification des ecritures en RAM
		verification : PROCESS (wr)
			VARIABLE k : natural := 0;
			VARIABLE boucle : natural := 1;
			VARIABLE e : t_ecriture;
			VARIABLE nb_erreurs : natural := 0;
		BEGIN
			IF rising_edge(wr) AND (csram1 = '1' OR csram2 = '1' OR csram3 = '1') THEN
				e := attendu(programme, k);
				REPORT "Ecriture RAM : (" & hex(Adr_buf) & ") <- " & hex(D)
					SEVERITY note;
				IF Adr_buf /= e.adr OR D /= e.val THEN
					REPORT "ERREUR : ecriture attendue (" & hex(e.adr) & ") <- " & hex(e.val)
						SEVERITY error;
					nb_erreurs := nb_erreurs + 1;
				END IF;
				k := k + 1;
				IF k = nb_attendu(programme) THEN
					IF nb_erreurs = 0 THEN
						REPORT "Programme " & integer'image(programme) & " : boucle "
							& integer'image(boucle) & " terminee, toutes les ecritures sont correctes"
							SEVERITY note;
					ELSE
						REPORT "Programme " & integer'image(programme) & " : boucle "
							& integer'image(boucle) & " terminee avec " & integer'image(nb_erreurs)
							& " erreur(s)" SEVERITY error;
					END IF;
					nb_erreurs := 0;
					k := 0;
					boucle := boucle + 1;
				END IF;
			END IF;
		END PROCESS verification;

end arch_test;
