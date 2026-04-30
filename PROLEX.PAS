program lexical;
type
  unite_synt=(cprog,cident,cvar,cptvir,c2pt,cvir,carray,ccrouv,cof,cinteger,
              cchar,cbool,cbyt,cptpt,cproc,cbegin,cend,c2ptegal,ccroferm,
              cplus,cmoins,cor,cnot,centier,cchaine,ccote,cegal,cdiff,
              cinfeg,csupeg,cinf,csup,cread,cparouv,cparfer,cwrite,cif,
              cthen,celse,cwhile,cdo,cmul,cdiv,cand,ceof,cpoint);
  sortes=(mot_cle,identif,proc_ident);
  unite_synt_set=set of unite_synt;
const
  debug_synt:array[unite_synt] of string[12]=(
              'prog','ident','var','ptvir','2pt','vir','array','crouv',
              'of','integer','char','bool','byt','ptpt','proc','begin',
              'end','2ptegal','croferm','plus','moins','or','not','entier',
              'chaine','cote','egal','diff','infeg','supeg','inf','sup',
              'read','parouv','parfer','write','if','then','else','while',
              'do','mul','div','and','eof','point');
  lib_mc:array[1..22] of string[10]=(
         'program','var','array','of','integer','char','boolean','byte',
         'procedure','begin','end','or','not','read','write','if','then',
         'else','while','do','div','and');
  typ_mc:array[1..22] of unite_synt=(
         cprog,cvar,carray,cof,cinteger,cchar,cbool,cbyt,cproc,cbegin,cend,
         cor,cnot,cread,cwrite,cif,cthen,celse,cwhile,cdo,cdiv,cand);
  xinst_wait='INSTRUCTION ATTENDUE ';
  xexp_wait='EXPRESSION ATTENDUE ';
  xvar_wait='VARIABLE ATTENDUE ';
  xarg_wait='ARGUMENT ATTENDU ';
  xmc_wait='MOT CLE ';
  xent_wait='ENTIER ATTENDU ';
var
  check_ok:boolean;
  count_err,prev_us_pos,prev_us_line,i_line:integer;
  nvar:string[10];
  nnum:integer;
  us:unite_synt;
  typ_cour:sortes;
  carc:char;
  nfile:string[13];
  vfile:text;
  lfile,prev_lfile:string;
  cfile:integer;
  bflow:boolean;
  const_str:string;
  i_ident:integer;
  tab_ident:array[1..500] of string[8];
  j_ident:integer;
  vunite:string[2];
  vdir:string;

procedure proc_err(cod_err:integer);
var
  i:integer;
begin
  inc(count_err);
  writeln;
  writeln('****** Ligne : ',prev_us_line);
  if i_line>prev_us_line then
      writeln(prev_lfile)
    else
      writeln(lfile);
  for i:=1 to prev_us_pos-1 do
    write(' ');
  writeln('^');
  writeln('****** Erreur : ',cod_err);
  case cod_err of
    1:writeln('NOMBRE ENTIER TROP GRAND');
    2:writeln('TROP DE VARIABLES DECLAREES');
    3:writeln('CARACTERE ILLEGAL');
   76,4:writeln(xinst_wait);
    5:writeln(xinst_wait,'APRES "DO"');
    6:writeln(xmc_wait,'"DO" ATTENDU');
    7:writeln(xexp_wait,'APRES "WHILE"');
    8:writeln(xinst_wait,'APRES "ELSE"');
   10:writeln(xinst_wait,'APRES "THEN"');
   11:writeln(xmc_wait,'"THEN" ATTENDU');
   12:writeln(xexp_wait,'APRES "IF"');
   14:writeln(xexp_wait,'APRES ","');
   15,21,26:writeln('")" ATTENDUE');
   17:writeln(xexp_wait);
   18,24:writeln('"(" ATTENDUE');
   20:writeln(xvar_wait,'APRES ","');
   23:writeln(xvar_wait);
   27:writeln(xexp_wait);
   28:writeln(xarg_wait,'APRES "NOT"');
   29,32,35:writeln(xarg_wait,'POUR OPERANDE');
   34,38:writeln(xexp_wait);
   37,57:writeln('"]" ATTENDU');
   40:writeln('AFFECTATION VIDE');
   41:writeln('":=" ATTENDU');
   44:writeln(xinst_wait,'APRES ";"');
   45:writeln(xmc_wait,'"END" ATTENDU');
   47:writeln(xinst_wait,'APRES "BEGIN"');
   48,51,66,68,71:writeln('";" ATTENDU');
   49,74:writeln(xmc_wait,'"BEGIN" ATTENDU');
   52:writeln('NOM DE PROCEDURE ATTENDU');
   53:writeln(xent_wait,'APRES ".."');
   54:writeln(xent_wait);
   55:writeln('ARGUMENT DE TYPE ATTENDU');
   56:writeln(xmc_wait,'"OF" ATTENDU');
   58:writeln('LIMITES DU TABLEAU ATTENDUES');
   59:writeln('"[" ATTENDU');
   61:writeln('IDENTIFICATEUR ATTENDU APRES ","');
   62:writeln('TYPE ATTENDU APRES ":"');
   63:writeln('":" ATTENDU');
   69:writeln('DECLARATION DE VARIABLE ATTENDUE');
   72:writeln('NOM DE PROGRAMME ATTENDU');
   73:writeln('"." ATTENDU');
   77:writeln(xmc_wait,'"PROGRAM" ATTENDU');
   80:writeln('Fin de fichier inattendue');
   81:writeln('Caractere(s) apres fin du programme');
  end;
  write('Return pour continuer...');readln;
end;

procedure fatal_err;
begin
  writeln('Arret sur erreur fatale...Impossible de poursuivre l''analyse.');
  close(vfile);
  halt;
end;

procedure lect;
begin
  inc(cfile);
  if cfile>length(lfile) then
      begin
        if not(eof(vfile)) then
            begin
              prev_lfile:=lfile;
              readln(vfile,lfile);
              inc(i_line);
              writeln;
              writeln('"',lfile,'"');     (*deboguage*)
              cfile:=0;
              carc:=' ';
            end
          else
            begin
              carc:=^z;
            end;
      end
    else
      begin
        carc:=lfile[cfile];
      end;
end;

procedure concar;
begin
  if carc in ['A'..'Z'] then
      carc:=chr(ord('a')+ord(carc)-ord('A'));
  if length(nvar)<10 then
      nvar:=nvar+carc;
end;

procedure concent;
begin
  if nnum<(32768-ord(carc)+ord('0'))/10 then
      begin
        nnum:=nnum*10+ord(carc)-ord('0');
        bflow:=false;
      end
    else
      if not(bflow) then
          begin
            bflow:=true;
            proc_err(1);
          end;
end;

procedure searchmc;
var
  f:boolean;
  i:integer;
begin
  i:=1;
  f:=false;
  while not(f) and (i<=22) do
  begin
    if lib_mc[i]=nvar then
        begin
          f:=true;
          us:=typ_mc[i];
        end
      else
        inc(i);
  end;
  if not(f) then
      begin
        us:=cident;
        i:=1;
        while (i<=i_ident) and (tab_ident[i]<>nvar) do
        begin
          inc(i);
        end;
        if i<=i_ident then
            j_ident:=i
          else
            begin
              inc(i_ident);
              if i_ident<=1000 then
                  begin
                    tab_ident[i_ident]:=nvar;
                    j_ident:=i_ident;
                  end
                else
                  begin
                    proc_err(2);
                    fatal_err;
                  end;
            end;
      end;
end;

procedure carchaine;
begin
  const_str:=const_str+carc;
end;

procedure automate;
var
  f:boolean;
begin
  nvar:='';
  bflow:=false;
  nnum:=0;
  const_str:='';
  while carc=' ' do lect;
  prev_us_pos:=cfile;
  prev_us_line:=i_line;
  case carc of
    'a'..'z':begin
               concar;
               lect;
               while carc in ['a'..'z','0'..'9'] do
               begin
                 concar;
                 lect;
               end;
               searchmc;
             end;
    '0'..'9':begin
               concent;
               lect;
               while carc in ['0'..'9'] do
               begin
                 concent;
                 lect;
               end;
               us:=centier;
             end;
    ';':begin
          us:=cptvir;
          lect;
        end;
    ',':begin
          us:=cvir;
          lect;
        end;
    '+':begin
          us:=cplus;
          lect;
        end;
    '[':begin
          us:=ccrouv;
          lect;
        end;
    ']':begin
          us:=ccroferm;
          lect;
        end;
    '(':begin
          us:=cparouv;
          lect;
        end;
    ')':begin
          us:=cparfer;
          lect;
        end;
    '-':begin
          us:=cmoins;
          lect;
        end;
    '=':begin
          us:=cegal;
          lect;
        end;
    '*':begin
          us:=cmul;
          lect;
        end;
    ':':begin
          lect;
          if carc='=' then
              begin
                lect;
                us:=c2ptegal;
              end
            else
              us:=c2pt;
        end;
    '.':begin
          lect;
          if carc='.' then
              begin
                lect;
                us:=cptpt;
              end
            else
              us:=cpoint;
        end;
    '<':begin
          lect;
          case carc of
            '>':begin
                  us:=cdiff;
                  lect;
                end;
            '=':begin
                  us:=cinfeg;
                  lect;
                end;
            else
              us:=cinf;
          end;
        end;
    '>':begin
          lect;
          if carc='=' then
              begin
                lect;
                us:=csupeg;
              end
            else
              us:=csup;
        end;
    '''':begin
           lect;
           f:=false;
           while not(f) do
           begin
             carchaine;
             lect;
             if carc='''' then
                 begin
                   lect;
                   if carc='''' then
                       begin
                         carchaine;
                         lect;
                       end
                     else
                       f:=true;
                 end;
           end;
           us:=cchaine;
         end;
     ^z:begin
          us:=ceof;
        end;
      else
        proc_err(3);
  end;
  write('[');
  case us of
    centier:write('''',nnum,''':');
    cident:write('''',nvar,''':');
    cchaine:write('''',const_str,''':');
  end;
  write(debug_synt[us],']');
end;

procedure lexico;
begin
  automate;
end;

procedure avance(usc:unite_synt_set);
begin
  while not(us in usc) do
    lexico;
end;

procedure instb;forward;

procedure next5;
begin
  if us=cptvir then
      begin
        lexico;
        instb;
        if not(check_ok) then
            begin
              proc_err(76);
              check_ok:=true;
            end;
      end;
end;

procedure inst;forward;

procedure instb;
begin
  inst;
  if check_ok then
      begin
        next5;
        if not(check_ok) then
            begin
              proc_err(4);
              check_ok:=true;
            end;
      end;
end;

procedure expression;forward;

procedure whileinst;
begin
  if us=cwhile then
      begin
        lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(7);
              avance([cdo]);
              check_ok:=true;
            end;
        if us=cdo then
            lexico
          else
            begin
              proc_err(6);
              avance([cident,cread,cwrite,cif,cwhile]);
            end;
        instb;
        if not(check_ok) then
            begin
              proc_err(5);
              check_ok:=true;
            end;
      end
    else
      check_ok:=false;
end;

procedure next4;
begin
  if us=celse then
      begin
        lexico;
        inst;
        if not(check_ok) then
            begin
              proc_err(8);
              check_ok:=true;
            end;
      end;
end;

procedure ifinst;
begin
  if us=cif then
      begin
        lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(12);
              avance([cthen]);
              check_ok:=true;
            end;
        if us=cthen then
            lexico
          else
            begin
              proc_err(11);
              avance([cident,cread,cwrite,cif,cwhile]);
            end;
        inst;
        if not(check_ok) then
            begin
              proc_err(10);
              check_ok:=true;
            end;
        next4;
        if not(check_ok) then
            begin
              proc_err(9);
              check_ok:=true;
            end;
      end
    else
      check_ok:=false;
end;

procedure bloce;forward;

procedure inststruc;
begin
  ifinst;
  if not(check_ok) then
      begin
        check_ok:=true;
        whileinst;
        if not(check_ok) then
            begin
              check_ok:=true;
              bloce;
            end;
      end;
end;

procedure suite6;
begin
  if us=cvir then
      begin
        lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(14);
              check_ok:=true;
            end;
        suite6;
        if not(check_ok) then
            begin
              proc_err(13);
              check_ok:=true;
            end;
      end;
end;

procedure ecriture;
begin
  if us=cwrite then
      begin
        lexico;
        if us=cparouv then
            lexico
          else
            begin
              proc_err(18);
              avance([cplus,cmoins,cident,cparouv,cnot,cchaine]);
            end;
        expression;
        if not(check_ok) then
            begin
              proc_err(17);
              check_ok:=true;
              avance([cvir,cparfer]);
            end;
        suite6;
        if not(check_ok) then
            begin
              proc_err(16);
              check_ok:=true;
            end;
        if us=cparfer then
            lexico
          else
            proc_err(15);
      end
    else
      check_ok:=false;
end;

procedure variable;forward;

procedure suite7;
begin
  if us=cvir then
      begin
        lexico;
        variable;
        if not(check_ok) then
            begin
              proc_err(20);
              check_ok:=true;
            end;
        suite7;
        if not(check_ok) then
            begin
              proc_err(19);
              check_ok:=true;
            end;
      end;
end;

procedure lecture;
begin
  if us=cread then
      begin
        lexico;
        if us=cparouv then
            lexico
          else
            begin
              proc_err(24);
              avance([cident]);
            end;
        variable;
        if not(check_ok) then
            begin
              proc_err(23);
              check_ok:=true;
              avance([cvir,cparfer]);
            end;
        suite7;
        if not(check_ok) then
            begin
              proc_err(22);
              check_ok:=true;
            end;
        if us=cparfer then
            lexico
          else
            begin
              proc_err(21);
              avance([cparfer]);
              if us=cparfer then
                  lexico;
            end;
      end
    else
      check_ok:=false;
end;

procedure oprel;
begin
  case us of
    cegal,cdiff,cinfeg,csupeg,cinf,csup:lexico;
    else check_ok:=false;
  end;
end;

procedure cte;
begin
  case us of
    centier,cchaine,ccote:lexico;
    else check_ok:=false;
  end;
end;

procedure next2;forward;

procedure facteur;
begin
  if us=cident then
      begin
        lexico;
        next2;
        if not(check_ok) then
            begin
              proc_err(25);
              check_ok:=true;
            end;
      end
    else
      if us=cparouv then
          begin
            lexico;
            expression;
            if not(check_ok) then
                begin
                  proc_err(27);
                  check_ok:=true;
                  avance([cparfer]);
                end;
            if us=cparfer then
                lexico
              else
                proc_err(26);
          end
        else
          if us=cnot then
              begin
                lexico;
                facteur;
                if not(check_ok) then
                    begin
                      proc_err(28);
                      check_ok:=true;
                    end;
              end
            else
              cte;
end;

procedure opmult;
begin
  case us of
    cmul,cdiv,cand:lexico;
    else check_ok:=false;
  end;
end;

procedure terme;forward;

procedure suite5;
begin
  opmult;
  if check_ok then
      begin
        terme;
        if not(check_ok) then
            begin
              proc_err(29);
              check_ok:=true;
            end;
      end
    else
      check_ok:=true;
end;

procedure terme;
begin
  facteur;
  if check_ok then
      begin
        suite5;
        if not(check_ok) then
            begin
              proc_err(30);
              check_ok:=true;
            end;
      end;
end;

procedure opad;
begin
  case us of
    cplus,cmoins,cor:lexico;
    else check_ok:=false;
  end;
end;

procedure signe;
begin
  case us of
    cplus,cmoins:lexico;
  end;
end;

procedure suite4;
begin
  opad;
  if check_ok then
      begin
        terme;
        if not(check_ok) then
            begin
              proc_err(32);
              check_ok:=true;
            end;
        suite4;
        if not(check_ok) then
            begin
              proc_err(31);
              check_ok:=true;
            end;
      end
    else
      check_ok:=true;
end;

procedure expsimple;
begin
  signe;
  if check_ok then
      begin
        terme;
        if not(check_ok) then
            begin
              proc_err(34);
              check_ok:=true;
            end;
        suite4;
        if not(check_ok) then
            begin
              proc_err(33);
              check_ok:=true;
            end;
      end;
end;

procedure next3;
begin
  oprel;
  if check_ok then
      begin
        expsimple;
        if not(check_ok) then
            begin
              proc_err(35);
              check_ok:=true;
            end;
      end
    else
      check_ok:=true;
end;

procedure expression;
begin
  expsimple;
  if check_ok then
      begin
        next3;
        if not(check_ok) then
            begin
              proc_err(36);
              check_ok:=true;
            end;
      end;
end;

procedure next2;
begin
  if us=ccrouv then
      begin
        lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(38);
              check_ok:=true;
              avance([ccroferm]);
            end;
        if us=ccroferm then
            lexico
          else
            proc_err(37);
      end;
end;

procedure variable;
begin
  if us=cident then
      begin
        lexico;
        next2;
        if not(check_ok) then
            begin
              proc_err(39);
              check_ok:=true;
            end;
      end
    else
      check_ok:=false;
end;

procedure next1;
begin
  next2;
  if check_ok then
      begin
        if us=c2ptegal then
            lexico
          else
            begin
              avance([cplus,cmoins,cident,cparouv,cnot,cchaine]);
              proc_err(41);
            end;
        expression;
        if not(check_ok) then
            begin
              proc_err(40);
              check_ok:=true;
              avance([cptvir,cend]);
            end;
      end
    else
      check_ok:=true;
end;

procedure instsimple;
begin
  if us=cident then
      begin
        lexico;
        next1;
        if not(check_ok) then
            begin
              proc_err(42);
              check_ok:=true;
            end;
      end
    else
      begin
        lecture;
        if not(check_ok) then
            begin
              check_ok:=true;
              ecriture;
            end;
      end;
end;

procedure inst;
begin
  instsimple;
  if not(check_ok) then
      begin
        check_ok:=true;
        inststruc;
      end;
end;

procedure suite1;
begin
  if us=cptvir then
      begin
        lexico;
        inst;
        if not(check_ok) then
            begin
              proc_err(44);
              check_ok:=true;
            end;
        suite1;
        if not(check_ok) then
            begin
              proc_err(43);
              check_ok:=true;
            end;
      end;
end;

procedure bloce;
begin
  if us=cbegin then
      begin
        lexico;
        inst;
        if not(check_ok) then
            begin
              proc_err(47);
              avance([cend,cptvir]);
              check_ok:=true;
            end;
        suite1;
        if not(check_ok) then
            begin
              proc_err(46);
              check_ok:=true;
            end;
        if us=cend then
            lexico
          else
            begin
              proc_err(45);
              avance([cend]);
              if us=cend then   (* pour depasser *)
                  lexico;
            end;
      end
    else
      check_ok:=false;
end;

procedure blocd;forward;

procedure declproc;
begin
  if us=cproc then
      begin
        lexico;
        if us=cident then
            lexico
          else
            begin
              proc_err(52);
              avance([cptvir]);
            end;
        if us=cptvir then
            lexico
          else
            begin
              avance([cvar,cbegin]);
              proc_err(51);
            end;
        blocd;
        if not(check_ok) then
            begin
              proc_err(50);
              check_ok:=true;
            end;
        bloce;
        if not(check_ok) then
            begin
              proc_err(49);
              check_ok:=true;
              avance([cptvir]);
            end;
        if us=cptvir then
            lexico
          else
            proc_err(48);
      end
    else
      check_ok:=false;
end;

procedure index;
begin
  if us=centier then
      begin
        lexico;
        if us=cptpt then
            lexico
          else
            begin
              proc_err(54);
              avance([cident]);
            end;
        if us=centier then
            lexico
          else
            proc_err(53);
      end
    else
      check_ok:=false;
end;

procedure typdef;
begin
  case us of
    cinteger,cchar,cbool,cbyt:lexico;
    else check_ok:=false;
  end;
end;

procedure typtab;
begin
  if us=carray then
      begin
        lexico;
        if us=ccrouv then
            lexico
          else
            begin
              proc_err(59);
              avance([cident]);
            end;
        index;
        if not(check_ok) then
            begin
              proc_err(58);
              check_ok:=true;
              avance([ccroferm]);
            end;
        if us=ccroferm then
            lexico
          else
            begin
              proc_err(57);
              avance([cof]);
            end;
        if us=cof then
            lexico
          else
            begin
              avance([cinteger,cchar,cbool,cbyt]);
              proc_err(56);
            end;
        typdef;
        if not(check_ok) then
            begin
              proc_err(55);
              check_ok:=true;
              avance([cptvir]);
            end;
      end
    else
      check_ok:=false;
end;

procedure tipe;
begin
  typdef;
  if not(check_ok) then
      begin
        check_ok:=true;
        typtab;
      end;
end;

procedure suite3;
begin
  if us=cvir then
      begin
        lexico;
        if us=cident then
            lexico
          else
            proc_err(61);
        suite3;
        if not(check_ok) then
            begin
              proc_err(60);
              check_ok:=true;
            end;
      end;
end;

procedure declvar;
begin
  if us=cident then
      begin
        lexico;
        suite3;
        if not(check_ok) then
            begin
              proc_err(64);
              check_ok:=true;
            end;
        if us=c2pt then
            lexico
          else
            begin
              proc_err(63);
              avance([carray,cinteger,cchar,cbool,cbyt]);
            end;
        tipe;
        if not(check_ok) then
            begin
              proc_err(62);
              check_ok:=true;
              avance([cvir,cptvir]);
            end;
      end
    else
      check_ok:=false;
end;

procedure suite2;
begin
  declproc;
  if check_ok then
      begin
        suite2;
        if not(check_ok) then
            begin
              proc_err(65);
              check_ok:=true;
            end;
      end
    else
      check_ok:=true;
end;

procedure suite11;forward;

procedure next20;
begin
  declvar;
  if check_ok then
      begin
        suite11;
        if not(check_ok) then
            begin
              proc_err(66);
              check_ok:=true;
            end;
      end
    else
      check_ok:=true;
end;

procedure suite11;
begin
  if us=cptvir then
      begin
        lexico;
        next20;
        if not(check_ok) then
            begin
              proc_err(67);
              check_ok:=true;
            end;
      end
    else
      check_ok:=false;
end;

procedure dvar;
begin
  if us=cvar then
      begin
        lexico;
        declvar;
        if not(check_ok) then
            begin
              proc_err(69);
              check_ok:=true;
              avance([cptvir]);
            end;
        suite11;
        if not(check_ok) then
            begin
              proc_err(68);
              check_ok:=true;
            end;
      end;
end;

procedure blocd;
begin
  dvar;
  if check_ok then
      begin
        suite2;
        if not(check_ok) then
            begin
              proc_err(70);
              check_ok:=true;
            end;
      end;
end;

procedure entprog;
begin
  if us=cprog then
      begin
        lexico;
        if us=cident then
            lexico
          else
            begin
              proc_err(72);
              avance([cptvir]);
            end;
        if us=cptvir then
            lexico
          else
            begin
              proc_err(71);
              avance([cproc,cvar,cbegin]);
            end;
      end
    else
      check_ok:=false;
end;

procedure axiome;
begin
  entprog;
  if check_ok then
      begin
        blocd;
        if not(check_ok) then
            begin
              proc_err(75);
              check_ok:=true;
              avance([cbegin]);
            end;
        bloce;
        if not(check_ok) then
            begin
              proc_err(74);
              check_ok:=true;
              avance([cpoint]);
            end;
        if us=cpoint then
            lexico
          else
            proc_err(73);
      end;
end;

procedure init_analyse;
begin
  check_ok:=true;
  assign(vfile,nfile);
  reset(vfile);
  cfile:=0;
  lfile:='';
  count_err:=0;
  i_ident:=0;
  i_line:=0;
  carc:=' ';
  lexico;
  axiome;
  if not(check_ok) then
      begin
        proc_err(77);
      end;
  writeln;
  writeln('Fin de l''analyse de "',vunite[1],':',vdir,'\',nfile,'"');
  writeln('Il y a ',count_err,' Erreur(s)');
  close(vfile);
end;

procedure askfile;
var
  f,h:boolean;
  ch:string[1];
  def_dir:string;

  procedure get_unite;
  begin
    f:=false;
    repeat
      write('NOM DE L''UNITE (CR: Retour fichier) : ');
      readln(vunite);
      if length(vunite)>0 then
          begin
            {$i-}
            chdir(vunite[1]+':'+'\');
            if ioresult<>0 then
                writeln('Unite "',vunite[1],':" inaccessible !!! (TRY AGAIN)')
              else
                f:=true;
            {$i+}
          end
        else
          h:=true;
    until h or f;
  end;

  procedure get_dir;
  begin
    f:=false;
    repeat
      write('NOM DU REPERTOIRE (CR: Retour fichier) : ');
      readln(vdir);
      if length(vdir)>0 then
          begin
            {$i-}
            chdir(vdir);
            if ioresult<>0 then
                writeln('Directory inaccessible !!! (TRY AGAIN)')
              else
                f:=true;
            {$i+}
          end
        else
          h:=true;
    until h or f;
  end;

  procedure get_file;

    procedure get_choix;
    begin
      writeln('          1:Changer d''unit‚.');
      writeln('          2:Changer de repertoire');
      writeln('          3:Saisir fichier');
      writeln('      Autre:Quitter');
      write  ('                     Votre choix : ');
      readln(ch);
      if ch='' then ch:=' ';
      case ch[1] of
        '1':begin
              get_unite;
              get_file;
            end;
        '2':begin
              get_dir;
              get_file;
            end;
        '3':get_file;
        else
          h:=true;
      end;
    end;

  begin
    h:=false;
    f:=false;
    repeat
      getdir(0,def_dir);
      vunite:=def_dir[1]+':';
      vdir:=copy(def_dir,3,length(def_dir)-2);
      writeln('Unite courante     : ',vunite);
      writeln('Repertoire courant : ',vdir);
      write('NOM DU FICHIER (CR pour Choix) [.LEX] : ');
      readln(nfile);
      if length(nfile)=0 then
          get_choix
        else
          begin
            {$i-}
            if pos('.',nfile)=0 then
                nfile:=nfile+'.lex';
            assign(vfile,nfile);
            reset(vfile);
            if ioresult<>0 then
                begin
                  writeln('Fichier inaccessible !!!');
                  get_choix;
                end
              else
                begin
                  f:=true;
                  close(vfile);
                end;
            {$i+}
          end;
    until h or f;
  end;

  procedure get_param;
  begin
    if paramcount=0 then
        get_file
      else
        begin
          getdir(0,def_dir);
          vunite:=def_dir[1]+':';
          vdir:=copy(def_dir,3,length(def_dir)-2);
          nfile:=paramstr(1);
          if pos('.',nfile)=0 then
              nfile:=nfile+'.lex';
          {$i-}
          assign(vfile,nfile);
          reset(vfile);
          if ioresult<>0 then
              begin
                writeln('Fichier en parametre inaccessible...');
                get_file;
              end
            else
              close(vfile);
          {$i+}
        end;
  end;

begin
  h:=false;
  get_param;
  if not(h) then
      begin
        init_analyse;
      end;
end;

BEGIN
  writeln;
  askfile;
END.