PROGRAM LEXICO;
   TYPE

        UNITESYNT=(CDEBUT,CFIN,CFAIRE,CFAIT,CPLUS,CMOINS,CDIV,CMULT,CMOD,CPTVIRG,C2PTEG,CEGAL,
             CDIFF,CENT,CPAROUV,CPARFER,CIDENT);
             VAR
              F:TEXT;
              US:UNITESYNT;
              CARC:CHAR;
              L0,LIGNE:STRING[255];
              IMAX,IC:0..256;
              NVAR:STRING[8];
              NNUM:integer;

PROCEDURE MESERROR;
begin
end;

PROCEDURE LECT;
  VAR
  CARC:CHAR;
  BEGIN
    IF IC>IMAX THEN
      BEGIN
         WRITELN(LIGNE);
         MESERROR;
         LIGNE:=L0;
         IF EOF(F) THEN
           HALT
           ELSE
           BEGIN
             IMAX:=0;IC:=1;
             WHILE NOT EOLN(F) DO
             BEGIN
               IMAX:=IMAX+1;
               READ(CARC);
               LIGNE[iC]:=CARC;
             END;
             READLN;
             WHILE EOLN(F) DO
             BEGIN
                 IC:=IC+1;
                 CARC:='';
             END;

             BEGIN
               CARC:=LIGNE[IC];
               IC:=IC+1;
             END;
           END;
      END;
  END;
  PROCEDURE ERROR0;
  BEGIN
  END;
 PROCEDURE ERROR1;
  BEGIN
  END;

  PROCEDURE CONCAR;
    BEGIN
      if length(nvar)<8 then
         nvar:=nvar+carc
        else
        begin
          writeln(' IDENTIFICATEUR OU MOT_CLE TROP LONG ');
        end;

  END;
  PROCEDURE CONCENT;
  BEGIN
  END;
  PROCEDURE SEACHMC;
  BEGIN
  END;
  PROCEDURE AUTOMATE;
  BEGIN
    WHILE CARC=' ' DO
    LECT;
    CASE CARC OF
    'A'..'Z':BEGIN
               CONCAR;
               LECT;
               WHILE CARC IN ['A'..'Z','0'..'9'] DO
               BEGIN
                CONCAR;
                LECT;
               END;
               SEACHMC;
             END;
     '0'..'9':BEGIN
                CONCENT;
                LECT;
                WHILE CARC IN ['0'..'9'] DO
                BEGIN
                  CONCENT;
                  LECT;
                END;
                US:=CENT;
              END;
    CASE CARC OF
    '+':BEGIN
            LECT;
            US:= CPLUS;
           END;
    CASE CARC OF
    '-':BEGIN
            LECT;
            US:= CMOINS;
           END;
    CASE CARC OF
    '=':BEGIN
            LECT;
            US:= CEGAL;
           END;
    CASE CARC OF
    ';':BEGIN
            LECT;
            US:= CPVIRG;
           END;
    CASE CARC OF
    '*':BEGIN
            LECT;
            US:= CMULT;
           END;
    CASE CARC OF
    '(':BEGIN
            LECT;
            US:= CPAROUV;
           END;
    CASE CARC OF
    ')':BEGIN
            LECT;
            US:= CPARFER;
           END;
    CASE CARC OF
    '#':BEGIN
            LECT;
            US:= CDIFF;
           END;
    CASE CARC OF
    ':':BEGIN
              LECT;
              IF CARC='=' THEN
              BEGIN
                US:=C2PTEG;
                LECT;
              END
              ELSE
              ERROR(0);
            END;
    CASE CARC OF
    '/':BEGIN
            LECT;
            IF CARC ='/' THEN
            BEGIN
              US:=CMOD;
              LECT;
            END
            ELSE
            IF CARC='*' THEN
            BEGIN
              LECT;
              WHILE CARC<>'*' DO
              BEGIN
                LECT;
                WHILE CARC='*' DO
                LECT;
                IF CARC<>'/' THEN
                WHILE (CARC<>'*') OR (CARC<>'/') DO
                LECT;
                AUTOMATE;
                end
                ELSE
                BEGIN
                  US:=CDIV;
                  LECT;
                END;
                else
                US:=ERROR(1);
                lect;
                end;
              END;
            end;
         END.

