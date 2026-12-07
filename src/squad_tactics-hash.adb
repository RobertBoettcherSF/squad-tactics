-- File: src/squad_tactics-hash.adb | Version: 0.1.0 | Updated: 2026-12-07

package body Squad_Tactics.Hash is

   use type Interfaces.Unsigned_64;

   Prime : constant Hash_Value := 16#0000_0100_0000_01B3#;

   function FNV_1a (Text : String) return Hash_Value is
      Result : Hash_Value := Offset_Basis;
   begin
      for C of Text loop
         Result := (Result xor Hash_Value (Character'Pos (C))) * Prime;
      end loop;
      return Result;
   end FNV_1a;

   function Image (Value : Hash_Value) return String is
      Digits_Table : constant String := "0123456789abcdef";
      Result       : String (1 .. 16);
      Rest         : Hash_Value := Value;
   begin
      for I in reverse Result'Range loop
         Result (I) := Digits_Table (Digits_Table'First + Natural (Rest and 15));
         Rest := Rest / 16;
      end loop;
      return Result;
   end Image;

end Squad_Tactics.Hash;
