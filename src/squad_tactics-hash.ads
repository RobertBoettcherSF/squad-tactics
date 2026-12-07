-- File: src/squad_tactics-hash.ads | Version: 0.1.0 | Updated: 2026-12-07
--  Integer-only state hash (FNV-1a, 64 bit). Native and wasm builds must
--  produce the same value for the same input, so no floating point here.

with Interfaces;

package Squad_Tactics.Hash is

   subtype Hash_Value is Interfaces.Unsigned_64;

   Offset_Basis : constant Hash_Value := 16#CBF2_9CE4_8422_2325#;

   function FNV_1a (Text : String) return Hash_Value;

   function Image (Value : Hash_Value) return String
     with Post => Image'Result'Length = 16;
   --  Sixteen lower-case hex digits.

end Squad_Tactics.Hash;
