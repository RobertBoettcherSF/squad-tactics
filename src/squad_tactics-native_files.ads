-- File: src/squad_tactics-native_files.ads | Version: 0.1.0 | Updated: 2026-12-07
--  Native-only file reading. The wasm build embeds data instead (later milestone).

package Squad_Tactics.Native_Files is

   function Read_All (Path : String) return String;
   --  Whole file as text. Fails with the path when it cannot be read.

end Squad_Tactics.Native_Files;
