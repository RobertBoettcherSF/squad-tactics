-- File: src/squad_tactics-text_table.ads | Version: 0.1.0 | Updated: 2026-12-07
--  Parser for data/ text files: one "key=value" per line, "#" starts a
--  comment line, blank lines are ignored. Pure (no file access), so the same
--  code runs natively and in wasm. Bad input fails with "<source>:<line>".

package Squad_Tactics.Text_Table is

   Max_Entries : constant := 64;
   Max_Key     : constant := 48;
   Max_Value   : constant := 200;

   type Table is private;

   procedure Parse (Content : String; Source : String; Into : out Table);

   function Count (T : Table) return Natural;

   function Get (T : Table; Key : String) return String;
   --  Fails (Diagnostics.Check) when the key is missing.

private

   type Entry_Type is record
      Key       : String (1 .. Max_Key)   := [others => ' '];
      Key_Len   : Natural := 0;
      Value     : String (1 .. Max_Value) := [others => ' '];
      Value_Len : Natural := 0;
   end record;

   type Entry_Array is array (1 .. Max_Entries) of Entry_Type;

   type Table is record
      Items : Entry_Array;
      Used  : Natural := 0;
   end record;

end Squad_Tactics.Text_Table;
