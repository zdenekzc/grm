MODULE Hello;

IMPORT InOut;

CONST
   Greeting = "Hello";

VAR
   count: INTEGER;

PROCEDURE Twice (n: INTEGER)
BEGIN
   InOut.WriteLn
   RETURN n + n
END Twice;

BEGIN
   count := Twice (21);
   InOut.WriteString (Greeting);
   InOut.WriteLn
END Hello.
