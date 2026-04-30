program lexical;
type
  unite_synt=(cprog,cident,cvar,cptvir,c2pt,cvir,carray,ccrouv,cof,cinteger,
              cchar,cbool,cbyt,cptpt,cproc,cbegin,cend,c2ptegal,ccroferm,
              cplus,cmoins,cor,cnot,centier,cchaine,ccote,cegal,cdiff,
              cinfeg,csupeg,cinf,csup,cread,cparouv,cparfer,cwrite,cif,
              cthen,celse,cwhile,cdo,cmul,cdiv,cand,ceof,cpoint);
  unite_synt_set=set of unite_synt;
  tftree=record
    nniv:byte;
    nlib:string[20];
  end;
  all_niv=(prog_niv,proc_niv,decl_niv,exec_niv);
  all_typ=(typ_byte,typ_int,typ_char,typ_bool,typ_array,typ_proc,typ_prog,
           typ_x);
  info_ident=record   {utilisation avec TAB_IDENT}
    typ:all_typ;
    case all_typ of
      typ_array:(fst,lst:integer; {limites inf,sup de ARRAY}
                 arr_typ:all_typ;arr_adr:integer);
      typ_proc:(proc_adr,proc_org,proc_fin:integer);
               {pointe dans TAB_EXEC (d‚clar‚ plus bas)}
    {et … l'‚x‚cution ...}
      typ_byte,typ_bool,typ_int:(val_ident:integer);
      typ_char:(val_char:char);
  end;
  info_array=record
     case all_typ of
       typ_byte,typ_bool,typ_int:(val_ident:integer);
       typ_char:(val_char:char);
  end;
  rec_const=record
    typ:unite_synt;
    case unite_synt of
      centier:(cnt_val:integer);
      cchaine:(cnt_ptr:^string);
  end;
  typ_exec=(t_org,t_oper,t_var,t_ident,t_cnt,t_fin,t_proc,t_kword,
            t_call,t_ret);
  typ_oper=(t_unaire,t_binaire); {pour diff‚rencier signe de l'addition}
  typ_kword=(t_if,t_while,t_read,t_write);
  info_exec=record
    ktyp:typ_kword;
    case typ_kword of
      t_if:(adr_else,adr_finsi:integer);
      t_while:(adr_ffaire:integer);
      t_read,t_write:(fin_opt:integer);
  end;
  rec_exec=record
    typ:typ_exec;
    case typ_exec of
      t_org:(prog_adr:integer);
      t_oper:(odat:unite_synt;otdat:typ_oper);
      t_var,t_proc:(vdat:info_ident);
      t_ident:(idat:integer);
      t_cnt:(cdat:integer);
      t_kword:(kdat:info_exec);
      t_call:(proc_adr:integer); {adresse procedure}
     {t_ret : rien (indique fin procedure)}
     {t_fin : rien (indique fin d'une expression)}
  end;

const
  max_e=1000;
  max_a=1000; {espace des tableaux}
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
  xsem_err='SEMANTIQUE : ';
var
  check_ok:boolean;
  check_e:boolean; {TRUE:derivation vide}
  count_err,prev_us_pos,prev_us_line,i_line:integer;
  nvar:string[10];
  nnum:integer;
  us:unite_synt;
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
  ftree:file of tftree;
  nftree:integer;
  cniv:byte;
  jtree:byte;
  list_tree:text;
  lecran:boolean;
  tab_tree:array[1..23] of boolean;
  what_bloc:all_niv;
  bloc_niv:integer;  {niveau d'emboitement...1 ->programme,global}
  decl_ident:array[1..500] of info_ident;
  first_decl:array[1..16] of integer; {1ere Var d'un bloc dans table ident}
                                      {profondeur max=16}
                                      {...pour eviter la r‚cursivit‚}
                                      {bien sur c'est : first_decl[bloc_niv]}
  fill_typ:integer; {sert pour renseigner la table des ident}
                    {initialis‚e dans DECLVAR et utilis‚e par}
                    {INDEX et TYPDEF}
                    {pointe le 1er ident concern‚ dans DECL_IDENT}
  stack_type:array[1..160] of all_typ; {type courant}
  stack_oper:array[1..80] of unite_synt;
  tab_const:array[1..100] of rec_const;
  ptr_i,ptr_o,ptr_c:integer;  {Pointeurs sur ces tables}
  tab_exec:array[1..max_e] of rec_exec;
  ptr_e:integer;
  typ_oper_cour:typ_oper;
  tab_array:array[1..max_a] of info_array;
  a_ident:integer;
  c_inst,c_ident:integer;
  sav_us:unite_synt;

procedure proc_err(cod_err:integer);
var
  i:integer;
begin
  if cod_err>0 then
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
      end
    else
      begin
        writeln;
        writeln('****** Arret de l''execution sur :');
      end;
  writeln('****** Erreur : ',abs(cod_err));
  case abs(cod_err) of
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
   41,89:writeln('":=" ATTENDU');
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
   82:writeln('TROP DE PROCEDURES EMBOITEES');
   83:writeln('NOM PROCEDURE DOIT ETRE UNIQUE');
   84:writeln('DOUBLE DECLARATION DANS UN MEME BLOC');
   85:writeln('IDENTIFICATEUR NON DECLARE');
   86:writeln('INDICES DE TABLE INCOMPATIBLES');
   87:writeln('"[" ATTENDU : VARIABLE INDICEE');
   88:writeln('TROP DE CONSTANTES UTILISEES');
   90:writeln('";" APRES APPEL DE PROCEDURE');
   91:writeln('ESPACE PROGRAMME COMPILE DEPASSE : SOURCE TROP IMPORTANT');
   92:writeln(xsem_err,'OPERANDE NE PEUT ETRE SIGNE');
   93:writeln(xsem_err,'OPERANDES DE TYPES INCOMPATIBLES');
   94:writeln(xsem_err,'OPERATEUR INCOMPATIBLE AVEC OPERANDE');
   95:writeln('ESPACE DECLARATION DE TABLES SATURES');
   96,97:writeln(xsem_err,'EXPRESSION LOGIQUE ATTENDUE');
   98:writeln(xsem_err,'L''INDICE DOIT ETRE UNE EXPRESSION ENTIERE');
   99:writeln('OPERATIONS D''E/S INTERDITES POUR CE TYPE D''EXPRESSION');
  100:writeln('INDICE DE TABLEAU HORS LIMITES');
   else
     writeln('Pas de message pour ce code ???');
  end;
  if cod_err>0 then
      begin
        write('Return pour continuer...');
        readln;
      end
    else
      begin
        close(vfile);
        close(ftree);
        halt;
      end;
end;

procedure fatal_err;
begin
  writeln('Arret sur erreur fatale...Impossible de poursuivre l''analyse.');
  close(vfile);
  close(ftree);
  halt;
end;

procedure inc_ptr_e;
begin
  inc(ptr_e);
  if ptr_e>max_e then
      begin
        proc_err(91);
        fatal_err;
      end;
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

procedure search_proc;
var
  i:integer;
begin
  i:=1;
  while (i<=i_ident) and (tab_ident[i]<>nvar) do
    inc(i);
  if i<=i_ident then
      proc_err(83)
    else
      begin
        inc(i_ident);
        if i_ident<=500 then
            begin
              tab_ident[i_ident]:=nvar;
              decl_ident[i_ident].typ:=typ_proc;
              j_ident:=i_ident;
              inc_ptr_e;
              decl_ident[i_ident].proc_adr:=ptr_e;
              tab_exec[ptr_e].typ:=t_proc;
              tab_exec[ptr_e].vdat:=decl_ident[i_ident];
            end
          else
            begin
              proc_err(2);
              fatal_err;
            end;
      end;
end;

procedure search_prog;
begin
  inc(i_ident);
  tab_ident[i_ident]:=nvar;
  decl_ident[i_ident].typ:=typ_prog;
  j_ident:=i_ident;
end;

procedure search_decl;
var
  i:integer;
begin
  i:=first_decl[bloc_niv];  {la recherche ne concerne que le dernier bloc}
  while (i<=i_ident) and (tab_ident[i]<>nvar) do
    inc(i);
  if i<=i_ident then
      proc_err(84)
    else
      begin
        inc(i_ident);
        if i_ident<=500 then
            begin
              tab_ident[i_ident]:=nvar;
              decl_ident[i_ident].typ:=typ_x; {le type est determin‚ plus loin}
              j_ident:=i_ident;
            end
          else
            begin
              proc_err(2);
              fatal_err;
            end;
      end;
end;

procedure search_exec;
var
  i:integer;
begin
  j_ident:=0;
  i:=i_ident; {la recherche s'arrete avant nom du programme}
  while (i>=2) and (tab_ident[i]<>nvar) do
    dec(i);
  if i<2 then
      proc_err(85)
    else
      j_ident:=i;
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
        case what_bloc of
          proc_niv:search_proc;
          decl_niv:search_decl;
          exec_niv:search_exec;
          prog_niv:search_prog;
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
               inc(ptr_c);
               if ptr_c>100 then
                   begin
                     proc_err(88);
                     fatal_err;
                   end
                 else
                   begin
                     tab_const[ptr_c].typ:=us;
                     tab_const[ptr_c].cnt_val:=nnum;
                   end;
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
           inc(ptr_c);
           if ptr_c>100 then
               begin
                 proc_err(88);
                 fatal_err;
               end
             else
               begin
                 tab_const[ptr_c].typ:=us;
                 new(tab_const[ptr_c].cnt_ptr);
                 tab_const[ptr_c].cnt_ptr^:=const_str;
               end;
         end;
     ^z:begin
          us:=ceof;
        end;
      else
        begin
          proc_err(3);
          automate;
        end;
  end;
  write('[');
  case us of
    centier:write('''',nnum,''':');
    cident:write('''',nvar,''':');
    cchaine:write('''',const_str,''':');
  end;
  write(debug_synt[us],']');
end;

procedure add_ident;
begin
  inc(ptr_i);
  inc_ptr_e;
  if us=cident then
      begin
        if j_ident<>0 then
            if decl_ident[j_ident].typ=typ_proc then
                begin
                  tab_exec[ptr_e].typ:=t_call;
                  tab_exec[ptr_e].proc_adr:=decl_ident[j_ident].proc_adr;
                end
              else
                begin
                  if decl_ident[j_ident].typ<>typ_array then
                      stack_type[ptr_i]:=decl_ident[j_ident].typ
                    else
                      stack_type[ptr_i]:=decl_ident[j_ident].arr_typ;
                  tab_exec[ptr_e].typ:=t_ident;
                  tab_exec[ptr_e].idat:=j_ident;
                end;
      end
    else
      begin
        case us of
          centier:stack_type[ptr_i]:=typ_int;
          cchaine:stack_type[ptr_i]:=typ_char;
        end;
        tab_exec[ptr_e].typ:=t_cnt;
        tab_exec[ptr_e].idat:=ptr_c;
      end;
end;

procedure empil_oper;
begin
  inc(ptr_o);
  stack_oper[ptr_o]:=us;
end;

procedure add_oper;
begin
  inc_ptr_e;
  tab_exec[ptr_e].typ:=t_oper;
  tab_exec[ptr_e].odat:=stack_oper[ptr_o];
  tab_exec[ptr_e].otdat:=t_binaire;
  if ptr_i>1 then
      begin
        if (stack_type[ptr_i] in [typ_bool,typ_char]) or
           (stack_type[ptr_i-1] in [typ_bool,typ_char]) then
            if (stack_type[ptr_i-1]<>stack_type[ptr_i]) then
                proc_err(93);
        case stack_oper[ptr_o] of
          cplus,cmoins:
          begin
            if (stack_type[ptr_i]=typ_bool) or
               ((stack_type[ptr_i]=typ_char) and
                (stack_oper[ptr_o]=cmoins)) then
                proc_err(94);
            dec(ptr_i);
          end;
          cand,cor:
          begin
            if stack_type[ptr_i]<>typ_bool then
                proc_err(94);
            dec(ptr_i);
          end;
          cmul,cdiv:
          begin
            if not(stack_type[ptr_i] in [typ_int,typ_byte]) then
                proc_err(94);
            dec(ptr_i);
          end;
          cegal,cdiff,cinfeg,csupeg,cinf,csup:
          begin
            if stack_type[ptr_i]=typ_bool then
                proc_err(94);
            dec(ptr_i);
            stack_type[ptr_i]:=typ_bool;
          end;
          c2ptegal:dec(ptr_i);
        end;
      end;
  dec(ptr_o);
end;

procedure depil_oper;
begin
  if ptr_o>0 then
      case us of
        c2ptegal,
        cand,cor:
          while (ptr_o>0) and (stack_oper[ptr_o] in
                               [cplus,cmoins,cdiv,cmul,cegal,cdiff,
                                cinfeg,csupeg,cinf,csup,cand,cor]) do
            add_oper;
        cegal,cdiff,cinfeg,csupeg,cinf,csup:
          while (ptr_o>0) and (stack_oper[ptr_o] in
                               [cplus,cmoins,cdiv,cmul,cegal,cdiff,
                                cinfeg,csupeg,cinf,csup]) do
            add_oper;
        cplus,cmoins:
          while (ptr_o>0) and (stack_oper[ptr_o] in
                               [cplus,cmoins,cdiv,cmul]) do
            add_oper;
        cmul,cdiv:
          while (ptr_o>0) and (stack_oper[ptr_o] in [cdiv,cmul]) do
            add_oper;
      end;
  empil_oper;
end;

procedure fin_exp;
begin
  inc_ptr_e;
  tab_exec[ptr_e].typ:=t_fin;
end;

procedure depil_io;
begin
  while ptr_o>0 do
    add_oper;
  if (ptr_i>0) and (stack_type[ptr_i]=typ_bool) then
      proc_err(99);
  ptr_i:=0;
  fin_exp;
end;

procedure lexico;
begin
  automate;
  if what_bloc=exec_niv then
      if us in [cident,centier,cchaine] then
          add_ident;
end;

procedure avance(usc:unite_synt_set);
begin
  while not(us in usc) do
    lexico;
end;

procedure fwrite(s:string);
var
  vtree:tftree;
begin
  vtree.nniv:=cniv;
  vtree.nlib:=s;
  inc(nftree);
  write(ftree,vtree);
end;

function fstr(x:integer):string;
var
  l:string;
begin
  str(x,l);
  fstr:=l;
end;

procedure tree_lexico;
var
  s:string;
begin
  inc(cniv);
  s:='*'+debug_synt[us];
  case us of
    centier:s:=s+':'''+fstr(nnum)+'''';
    cident:s:=s+':'''+nvar+'''';
    cchaine:s:=s+':'''+const_str+'''';
  end;
  fwrite(s);
  dec(cniv);
  lexico;
end;

procedure instb;forward;

procedure next5;
begin
  check_e:=false;
  inc(cniv);
  if us=cptvir then
      begin
        tree_lexico;
        instb;
        if not(check_ok) then
            begin
              proc_err(76);
              check_ok:=true;
            end;
        fwrite('next5');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure inst;forward;

procedure instb;
begin
  check_e:=false;
  inc(cniv);
  inst;
  if check_ok then
      begin
        next5;
        if not(check_ok) then
            begin
              proc_err(4);
              check_ok:=true;
            end;
        fwrite('instb');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure expression;forward;

procedure whileinst;
var
  sav_e:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cwhile then
      begin
        inc_ptr_e;
        sav_e:=ptr_e;
        tab_exec[sav_e].typ:=t_kword;
        tab_exec[sav_e].kdat.ktyp:=t_while;
        tree_lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(7);
              avance([cdo]);
              check_ok:=true;
            end;
        while ptr_o>0 do
          add_oper;
        if (ptr_i>0) and (stack_type[ptr_i]<>typ_bool) then
            proc_err(96);
        ptr_i:=0;
        fin_exp;
        if us=cdo then
            tree_lexico
          else
            begin
              proc_err(6);
              avance([cident,cread,cwrite,cif,cwhile]);
            end;
       { instb; }
        inst; {comme PASCAL standard}
        if not(check_ok) then
            begin
              proc_err(5);
              check_ok:=true;
            end;
        tab_exec[sav_e].kdat.adr_ffaire:=ptr_e+1;
        fwrite('whileinst');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure next4;
begin
  check_e:=false;
  inc(cniv);
  if us=celse then
      begin
        tree_lexico;
        inst;
        if not(check_ok) then
            begin
              proc_err(8);
              check_ok:=true;
            end;
        fwrite('next4');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure ifinst;
var
  sav_e:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cif then
      begin
        inc_ptr_e;
        sav_e:=ptr_e;
        tab_exec[sav_e].typ:=t_kword;
        tab_exec[sav_e].kdat.ktyp:=t_if;
        tree_lexico;
        expression;
        if not(check_ok) then
            begin
              proc_err(12);
              avance([cthen]);
              check_ok:=true;
            end;
        while ptr_o>0 do
          add_oper;
        if (ptr_i>0) and (stack_type[ptr_i]<>typ_bool) then
            proc_err(97);
        ptr_i:=0;
        fin_exp;
        if us=cthen then
            tree_lexico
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
        tab_exec[sav_e].kdat.adr_else:=ptr_e+1;
        next4;
        if not(check_ok) then
            begin
              proc_err(9);
              check_ok:=true;
            end;
        tab_exec[sav_e].kdat.adr_finsi:=ptr_e+1;
        fwrite('ifinst');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure bloce;forward;

procedure inststruc;
begin
  check_e:=false;
  inc(cniv);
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
  if check_ok then
      begin
        fwrite('inststruc');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure suite6;
begin
  check_e:=false;
  inc(cniv);
  if us=cvir then
      begin
        tree_lexico;
        expression;
        depil_io;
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
        fwrite('suite6');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure ecriture;
var
  sav_e:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cwrite then
      begin
        inc_ptr_e;
        sav_e:=ptr_e;
        tab_exec[sav_e].typ:=t_kword;
        tab_exec[sav_e].kdat.ktyp:=t_write;
        tree_lexico;
        if us=cparouv then
            tree_lexico
          else
            begin
              proc_err(18);
              avance([cplus,cmoins,cident,cparouv,cnot,cchaine]);
            end;
        expression;
        depil_io;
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
        tab_exec[sav_e].kdat.fin_opt:=ptr_e+1;
        if us=cparfer then
            tree_lexico
          else
            proc_err(15);
        fwrite('ecriture');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure variable;forward;

procedure suite7;
begin
  check_e:=false;
  inc(cniv);
  if us=cvir then
      begin
        tree_lexico;
        variable;
        depil_io;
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
        fwrite('suite7');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure lecture;
var
  sav_e:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cread then
      begin
        inc_ptr_e;
        sav_e:=ptr_e;
        tab_exec[sav_e].typ:=t_kword;
        tab_exec[sav_e].kdat.ktyp:=t_read;
        tree_lexico;
        if us=cparouv then
            tree_lexico
          else
            begin
              proc_err(24);
              avance([cident]);
            end;
        variable;
        depil_io;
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
        tab_exec[sav_e].kdat.fin_opt:=ptr_e+1;
        if us=cparfer then
            tree_lexico
          else
            begin
              proc_err(21);
              avance([cparfer]);
              if us=cparfer then
                  tree_lexico;
            end;
        fwrite('lecture');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure oprel;
begin
  check_e:=false;
  inc(cniv);
  case us of
    cegal,cdiff,cinfeg,csupeg,cinf,csup:begin depil_oper;tree_lexico; end;
    else check_ok:=false;
  end;
  if check_ok then
      begin
        fwrite('oprel');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure cte;
begin
  check_e:=false;
  inc(cniv);
  case us of
    centier,cchaine,ccote:tree_lexico;
    else check_ok:=false;
  end;
  if check_ok then
      begin
        fwrite('cte');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure next2;forward;

procedure facteur;
var
  sav_ptr_o:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cident then
      begin
        tree_lexico;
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
            sav_ptr_o:=ptr_o;
            tree_lexico;
            expression;
            if not(check_ok) then
                begin
                  proc_err(27);
                  check_ok:=true;
                  avance([cparfer]);
                end;
            while ptr_o>sav_ptr_o do
              add_oper;
            if us=cparfer then
                tree_lexico
              else
                proc_err(26);
          end
        else
          if us=cnot then
              begin
                tree_lexico;
                facteur;
                if not(check_ok) then
                    begin
                      proc_err(28);
                      check_ok:=true;
                    end;
                if stack_type[ptr_i]<>typ_bool then
                    proc_err(94);
                inc_ptr_e;
                tab_exec[ptr_e].typ:=t_oper;
                tab_exec[ptr_e].odat:=cnot;
                tab_exec[ptr_e].otdat:=t_unaire;
              end
            else
              cte;
  if check_ok then
      begin
        fwrite('facteur');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure opmult;
begin
  check_e:=false;
  inc(cniv);
  case us of
    cmul,cdiv,cand:begin depil_oper;tree_lexico; end;
    else check_ok:=false;
  end;
  if check_ok then
      begin
        fwrite('opmult');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure terme;forward;

procedure suite5;
begin
  check_e:=false;
  inc(cniv);
  opmult;
  if check_ok then
      begin
        check_e:=false;
        terme;
        if not(check_ok) then
            begin
              proc_err(29);
              check_ok:=true;
            end;
        fwrite('suite5');
        check_e:=false;
      end
    else
      begin
        check_e:=true;
        check_ok:=true;
      end;
  dec(cniv);
end;

procedure terme;
begin
  check_e:=false;
  inc(cniv);
  facteur;
  if check_ok then
      begin
        suite5;
        if not(check_ok) then
            begin
              proc_err(30);
              check_ok:=true;
            end;
        fwrite('terme');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure opad;
begin
  check_e:=false;
  inc(cniv);
  case us of
    cplus,cmoins,cor:begin depil_oper;tree_lexico; end;
    else check_ok:=false;
  end;
  if check_ok then
      begin
        fwrite('opad');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure signe;
begin
  typ_oper_cour:=t_unaire;
  check_e:=true;
  inc(cniv);
  case us of
    cplus,cmoins:
      begin
        sav_us:=us;
        tree_lexico;
        fwrite('signe');
        check_e:=false;
      end;
  end;
  typ_oper_cour:=t_binaire;
  dec(cniv);
end;

procedure suite4;
begin
  check_e:=false;
  inc(cniv);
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
        fwrite('suite4');
        check_e:=false;
      end
    else
      begin
        check_ok:=true;
        check_e:=true;
      end;
  dec(cniv);
end;

procedure expsimple;
var
  sav_check_e:boolean;
begin
  check_e:=false;
  inc(cniv);
  signe;
  if check_ok then
      begin
        sav_check_e:=check_e;
        terme;
        if not(sav_check_e) and (ptr_i>0) then
            begin
              if not(stack_type[ptr_i] in [typ_int,typ_byte]) then
                  proc_err(92);
              inc_ptr_e;
              tab_exec[ptr_e].typ:=t_oper;
              tab_exec[ptr_e].odat:=sav_us;
              tab_exec[ptr_e].otdat:=t_unaire;
            end;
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
        fwrite('expsimple');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure next3;
begin
  check_e:=false;
  inc(cniv);
  oprel;
  if check_ok then
      begin
        expsimple;
        if not(check_ok) then
            begin
              proc_err(35);
              check_ok:=true;
            end;
        fwrite('next3');
        check_e:=false;
      end
    else
      begin
        check_ok:=true;
        check_e:=true;
      end;
  dec(cniv);
end;

procedure expression;
begin
  check_e:=false;
  inc(cniv);
  expsimple;
  if check_ok then
      begin
        next3;
        if not(check_ok) then
            begin
              proc_err(36);
              check_ok:=true;
            end;
        fwrite('expression');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure next2;
var
  sav_o:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=ccrouv then
      begin
        sav_o:=ptr_o;
        tree_lexico;
        expression;
        while ptr_o>sav_o do
          add_oper;
        if (ptr_i>0) and not(stack_type[ptr_i] in [typ_byte,typ_int]) then
            proc_err(98);
        dec(ptr_i);
        fin_exp;
        if not(check_ok) then
            begin
              proc_err(38);
              check_ok:=true;
              avance([ccroferm]);
            end;
        if us=ccroferm then
            tree_lexico
          else
            proc_err(37);
        fwrite('next2');
        check_e:=false;
      end
    else
      begin
        check_e:=true;
        if (j_ident<>0) and (decl_ident[j_ident].typ=typ_array) then
            proc_err(87);
      end;
  dec(cniv);
end;

procedure variable;
begin
  check_e:=false;
  inc(cniv);
  if us=cident then
      begin
        tree_lexico;
        next2;
        if not(check_ok) then
            begin
              proc_err(39);
              check_ok:=true;
            end;
        fwrite('variable');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure next1;
begin
  check_e:=false;
  inc(cniv);
  next2;
  if (check_e and (us=c2ptegal)) or not(check_e) then
      begin
        if us=c2ptegal then
            begin
              if (j_ident<>0) and (decl_ident[j_ident].typ=typ_proc) then
                   proc_err(90);
              depil_oper;
              tree_lexico;
            end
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
        while ptr_o>0 do
          add_oper;
        ptr_i:=0;
        fin_exp;
        fwrite('next1');
        check_e:=false;
      end
    else
      begin
        check_ok:=true;
        check_e:=true;
      end;
  dec(cniv);
end;

procedure instsimple;
begin
  check_e:=false;
  inc(cniv);
  if us=cident then
      begin
        tree_lexico;
        next1;
        if check_e then
            begin
              if (j_ident<>0) and (decl_ident[j_ident].typ<>typ_proc) then
                  proc_err(89);
            end;
        if not(check_ok) then
            begin
              proc_err(42);
              check_ok:=true;
            end;
        fwrite('instsimple');
        check_e:=false;
      end
    else
      begin
        lecture;
        if not(check_ok) then
            begin
              check_ok:=true;
              ecriture;
            end;
        if check_ok then
            begin
              fwrite('instsimple');
              check_e:=false;
            end;
      end;
  dec(cniv);
end;

procedure inst;
begin
  check_e:=false;
  inc(cniv);
  instsimple;
  if not(check_ok) then
      begin
        check_ok:=true;
        inststruc;
      end;
  if check_ok then
      begin
        fwrite('inst');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure suite1;
begin
  check_e:=false;
  inc(cniv);
  if us=cptvir then
      begin
        tree_lexico;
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
        fwrite('suite1');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure bloce;
begin
  check_e:=false;
  what_bloc:=exec_niv;
  inc(cniv);
  if us=cbegin then
      begin
        tree_lexico;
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
            tree_lexico
          else
            begin
              proc_err(45);
              avance([cend]);
              if us=cend then   (* pour depasser *)
                  tree_lexico;
            end;
        fwrite('bloce');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure blocd;forward;

procedure declproc;
var
  sav_e:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=cproc then
      begin
        sav_e:=ptr_e+1;
        inc(bloc_niv);
        if bloc_niv>16 then
            begin
              proc_err(82);
              fatal_err;
            end
          else
            first_decl[bloc_niv]:=i_ident+1;
        what_bloc:=proc_niv;
        tree_lexico;
        if us=cident then
            tree_lexico
          else
            begin
              proc_err(52);
              avance([cptvir]);
            end;
        if us=cptvir then
            tree_lexico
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
        tab_exec[sav_e].vdat.proc_org:=ptr_e+1;
        bloce;
        if not(check_ok) then
            begin
              proc_err(49);
              check_ok:=true;
              avance([cptvir]);
            end;
        if us=cptvir then
            tree_lexico
          else
            proc_err(48);
        inc_ptr_e;
        tab_exec[ptr_e].typ:=t_ret;
        tab_exec[sav_e].vdat.proc_fin:=ptr_e+1;
        fwrite('declproc');
        check_e:=false;
        if bloc_niv<=16 then
            i_ident:=first_decl[bloc_niv];
                     {On garde la d‚claration de procedure}
        dec(bloc_niv);
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure index;
var
  lim_sup,lim_inf,i:integer;
begin
  check_e:=false;
  inc(cniv);
  if us=centier then
      begin
        lim_inf:=nnum;
        tree_lexico;
        if us=cptpt then
            tree_lexico
          else
            begin
              proc_err(54);
              avance([cident]);
            end;
        lim_sup:=nnum;
        if lim_sup<lim_inf then
            proc_err(86);
        if us=centier then
            tree_lexico
          else
            proc_err(53);
        for i:=fill_typ to i_ident do
        begin
          decl_ident[i].typ:=typ_array;
          decl_ident[i].fst:=lim_inf;
          decl_ident[i].lst:=lim_sup;
          {ARR_ADR sera determin‚ … l'execution}
        end;
        fwrite('index');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure typdef;
var
  i:integer;
  x:all_typ;
begin
  check_e:=false;
  inc(cniv);
  case us of
    cinteger,cchar,cbool,cbyt:
      begin
        case us of
          cinteger:x:=typ_int;
          cchar:x:=typ_char;
          cbool:x:=typ_bool;
          cbyt:x:=typ_byte;
        end;
        tree_lexico;
      end;
    else check_ok:=false;
  end;
  if check_ok then
      begin
        for i:=fill_typ to i_ident do
        begin
          if decl_ident[i].typ=typ_x then
              decl_ident[i].typ:=x
            else
              decl_ident[i].arr_typ:=x;
          inc_ptr_e;
          tab_exec[ptr_e].typ:=t_var;
          tab_exec[ptr_e].vdat:=decl_ident[i];
        end;
        fwrite('typdef');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure typtab;
begin
  check_e:=false;
  inc(cniv);
  if us=carray then
      begin
        tree_lexico;
        if us=ccrouv then
            tree_lexico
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
            tree_lexico
          else
            begin
              proc_err(57);
              avance([cof]);
            end;
        if us=cof then
            tree_lexico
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
        fwrite('typtab');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure tipe;
begin
  check_e:=false;
  inc(cniv);
  typdef;
  if not(check_ok) then
      begin
        check_ok:=true;
        typtab;
      end;
  if check_ok then
      begin
        fwrite('type');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure suite3;
begin
  check_e:=false;
  inc(cniv);
  if us=cvir then
      begin
        tree_lexico;
        if us=cident then
            tree_lexico
          else
            proc_err(61);
        suite3;
        if not(check_ok) then
            begin
              proc_err(60);
              check_ok:=true;
            end;
        fwrite('suite3');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure declvar;
begin
  check_e:=false;
  fill_typ:=i_ident;
  inc(cniv);
  if us=cident then
      begin
        tree_lexico;
        suite3;
        if not(check_ok) then
            begin
              proc_err(64);
              check_ok:=true;
            end;
        if us=c2pt then
            tree_lexico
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
        fwrite('declvar');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure suite2;
begin
  check_e:=false;
  inc(cniv);
  declproc;
  if check_ok then
      begin
        suite2;
        if not(check_ok) then
            begin
              proc_err(65);
              check_ok:=true;
            end;
        fwrite('suite2');
        check_e:=false;
      end
    else
      begin
        check_ok:=true;
        check_e:=true;
      end;
  dec(cniv);
end;

procedure suite11;forward;

procedure next20;
begin
  check_e:=false;
  inc(cniv);
  declvar;
  if check_ok then
      begin
        suite11;
        if not(check_ok) then
            begin
              proc_err(66);
              check_ok:=true;
            end;
        fwrite('next20');
        check_e:=false;
      end
    else
      begin
        check_ok:=true;
        check_e:=true;
      end;
  dec(cniv);
end;

procedure suite11;
begin
  check_e:=false;
  inc(cniv);
  if us=cptvir then
      begin
        tree_lexico;
        next20;
        if not(check_ok) then
            begin
              proc_err(67);
              check_ok:=true;
            end;
        fwrite('suite11');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure dvar;
begin
  check_e:=false;
  inc(cniv);
  if us=cvar then
      begin
        tree_lexico;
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
        fwrite('dvar');
        check_e:=false;
      end
    else
      check_e:=true;
  dec(cniv);
end;

procedure blocd;
begin
  check_e:=false;
  what_bloc:=decl_niv;
  inc(cniv);
  dvar;
  if check_ok then
      begin
        suite2;
        if not(check_ok) then
            begin
              proc_err(70);
              check_ok:=true;
            end;
        fwrite('blocd');
        check_e:=false;
      end;
  dec(cniv);
end;

procedure entprog;
begin
  check_e:=false;
  inc(bloc_niv);
  first_decl[1]:=1;
  what_bloc:=prog_niv;
  inc(cniv);
  if us=cprog then
      begin
        tree_lexico;
        if us=cident then
            tree_lexico
          else
            begin
              proc_err(72);
              avance([cptvir]);
            end;
        if us=cptvir then
            tree_lexico
          else
            begin
              proc_err(71);
              avance([cproc,cvar,cbegin]);
            end;
        fwrite('entprog');
        check_e:=false;
      end
    else
      check_ok:=false;
  dec(cniv);
end;

procedure axiome;
begin
  check_e:=false;
  inc(cniv);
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
        tab_exec[1].typ:=t_org;
        tab_exec[1].prog_adr:=ptr_e+1;
        bloce;
        if not(check_ok) then
            begin
              proc_err(74);
              check_ok:=true;
              avance([cpoint]);
            end;
        if us=cpoint then
            tree_lexico
          else
            proc_err(73);
        fwrite('axiome');
        check_e:=false;
      end;
  dec(cniv);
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
  what_bloc:=prog_niv;
  carc:=' ';
  typ_oper_cour:=t_binaire;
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

procedure is_pause_in_view;
begin
  inc(jtree);
  if jtree>20 then
      begin
        jtree:=1;
        write('TAPER ''CR'' POUR CONTINUER ... ');
        readln;
      end;
end;

procedure view_item(var vftree:tftree);
var
  i:byte;
begin
  if lecran then
      is_pause_in_view;
  for i:=1 to vftree.nniv-1 do
    if tab_tree[i] then
         write(list_tree,'|  ')
       else
         write(list_tree,'   ');
  if vftree.nlib[1]='*' then
      writeln(list_tree,'[',copy(vftree.nlib,2,length(vftree.nlib)-1),']')
    else
      writeln(list_tree,'<',vftree.nlib,'>');
end;

procedure read_item(r:integer;var vftree:tftree);
begin
  seek(ftree,r-1);
  read(ftree,vftree);
end;

procedure view_tree(r:integer);
var
  vftree:tftree;
  i,s,n:integer;
begin
  read_item(r,vftree);
  n:=vftree.nniv+1;
  view_item(vftree);
  if r>1 then
      begin
      {recherche le 1er fils "s" (s'il existe)}
        s:=0;
        i:=r-1;
        read_item(i,vftree);
        while (i>0) and (vftree.nniv>=n) do
        begin
          if vftree.nniv=n then
              s:=i;
          dec(i);
          if i>0 then
              read_item(i,vftree);
        end;
      {affiche la descendance}
        tab_tree[n]:=true;
        if s>0 then
            begin
              i:=s;
              while i<r do
              begin
                read_item(i,vftree);
                if vftree.nniv=n then
                    begin
                      if i=r-1 then
                          tab_tree[n]:=false;
                      view_tree(i);
                    end;
                inc(i);
              end;
            end;
      end;
end;

procedure init_view_tree;
var
  s:string;
begin
  writeln('**********************************');
  writeln('Liste de l''arbre de d‚rivation...');
  write('Sortie sur (<CR>: Ecran, "?": Imprimante) [.LST] : ');
  readln(s);
  if s='' then
      begin
        lecran:=true;
        assign(list_tree,'con');
        rewrite(list_tree);
      end
    else
      begin
        lecran:=false;
        if s[1]='?' then
            s:='prn'
          else
            if pos('.',s)=0 then
                s:=s+'.lst';
        assign(list_tree,s);
        rewrite(list_tree);
      end;
  jtree:=0;
  tab_tree[1]:=false;
  view_tree(nftree);
  close(list_tree);
  writeln('Fin du listing de l''arbre...');
end;

procedure eval_exp;
var
  sav_cnt,sav_var,x:integer;
begin
  sav_cnt:=ptr_c;
  while tab_exec[c_inst].typ<>t_fin do
  begin
    while tab_exec[c_inst].typ<>t_oper do
    begin
      inc(ptr_c);
      case tab_exec[c_inst].typ of
        t_cnt:tab_const[ptr_c]:=tab_const[tab_exec[c_inst].cdat];
        t_ident:
          case decl_ident[tab_exec[c_inst].idat].typ of
            typ_int,typ_byte,typ_bool:
            begin
              tab_const[ptr_c].typ:=centier;
              tab_const[ptr_c].cnt_val:=
                 decl_ident[tab_exec[c_inst].idat].val_ident;
            end;
            typ_char:
            begin
              tab_const[ptr_c].typ:=cchaine;
              new(tab_const[ptr_c].cnt_ptr);
              tab_const[ptr_c].cnt_ptr^:=
                 decl_ident[tab_exec[c_inst].idat].val_char;
            end;
            typ_array:
            begin
              sav_var:=tab_exec[c_inst].idat;
              eval_exp;
              x:=tab_const[ptr_c+1].cnt_val;
              if (x<decl_ident[sav_var].fst) or
                 (x>decl_ident[sav_var].lst) then
                  proc_err(-100)
                else
                  with decl_ident[sav_var] do
                    case arr_typ of
                      typ_int,typ_byte,typ_bool:
                      begin
                        tab_const[ptr_c].typ:=centier;
                        tab_const[ptr_c].cnt_val:=
                           tab_array[arr_adr+x-fst].val_ident;
                      end;
                      typ_char:
                      begin
                        tab_const[ptr_c].typ:=cchaine;
                        new(tab_const[ptr_c].cnt_ptr);
                        tab_const[ptr_c].cnt_ptr^:=
                           tab_array[arr_adr+x-fst].val_char;
                      end;
                    end;
            end;
          end;
      end;
      inc(c_inst);
    end;
    while tab_exec[c_inst].typ=t_oper do
      with tab_exec[c_inst] do
      begin
        case otdat of
          t_unaire:
            case odat of
              cmoins:tab_const[ptr_c].cnt_val:=-tab_const[ptr_c].cnt_val;
              cnot:
                if tab_const[ptr_c].cnt_val=1 then
                    tab_const[ptr_c].cnt_val:=0
                  else
                    tab_const[ptr_c].cnt_val:=1;
          t_binaire:
          begin
            case odat of
              cplus:
                if tab_const[ptr_c].typ=centier then
                    tab_const[ptr_c-1].cnt_val:=tab_const[ptr_c].cnt_val+
                                                tab_const[ptr_c-1].cnt_val
                  else
                    begin
                      tab_const[ptr_c-1].cnt_ptr^:=tab_const[ptr_c].cnt_ptr^+
                                                   tab_const[ptr_c-1].cnt_ptr^;
                      dispose(tab_const[ptr_c-1].cnt_ptr);
                    end;

            end;
            dec(ptr_c);
          end;
  end;
end;

procedure exec_data(a,b:integer);
begin
  while a<b do
  begin
    inc(c_ident);
    case tab_exec[a].typ of
      t_proc:
      begin
        decl_ident[c_ident]:=tab_exec[a].vdat;
        a:=tab_exec[a].vdat.proc_fin;
      end;
      t_var:
      begin
        decl_ident[c_ident]:=tab_exec[c_inst].vdat;
        if decl_ident[c_ident].typ=typ_array then
            with decl_ident[c_ident] do
              if a_ident+lst-fst+1>max_a then
                  proc_err(-95)
                else
                  begin
                    arr_adr:=a_ident+1;
                    a_ident:=a_ident+lst-fst+1;
                  end;
        inc(a);
      end;
    end;
  end;
end;

procedure exec_proc;forward;

procedure exec_while;
var
  sav_e,x:integer;
begin
  sav_e:=c_inst;
  inc(c_inst);
  eval_exp;
  x:=int_exp;
  while x=1 do
  begin
    while c_inst<tab_exec[sav_e].kdat.adr_ffaire do
      exec_inst;
    c_inst:=sav_e+1;
    eval_exp;
    x:=int_exp;
  end;
  c_inst:=tab_exec[sav_e].kdat.adr_ffaire;
end;

procedure exec_if;
var
  sav_e,x:integer;
begin
  sav_e:=c_inst;
  inc(c_inst);
  eval_exp;
  x:=int_exp;
  if x=1 then
      begin
        while c_inst<tab_exec[sav_e].kdat.adr_else do
          exec_inst;
        c_inst:=tab_exec[sav_e].kdat.adr_finsi;
      end
    else
      begin
        c_inst:=tab_exec[sav_e].kdat.adr_else;
        while c_inst<tab_exec[sav_e].kdat.adr_finsi do
          exec_inst;
      end;
end;

procedure exec_write;
var
  sav_e:integer;
begin
  sav_e:=c_inst;
  inc(c_inst);
  while c_inst<tab_exec[sav_e].kdat.fin_opt do
  begin
    eval_exp;
    case typ_exp of
      typ_int:write(int_exp);
      typ_char:write(str_exp);
    end;
  end;
  writeln; {entorse a PASCAL}
end;

procedure exec_read;
var
  sav_e,i:integer;
  c:char;
begin
  sav_e:=c_inst;
  inc(c_inst);
  while c_inst<tab_exec[sav_e].kdat.fin_opt do
  begin
    eval_exp;
    case typ_exp of
      typ_int:
      begin
        read(i);
        store_int(i);
      end;
      typ_char:
      begin
        read(c);
        store_char(c);
      end;
    end;
  end;
  writeln; {entorse a PASCAL}
end;

procedure exec_inst;
begin
  case tab_exec[c_inst].typ of
    t_call:exec_proc;
    t_kword:
      case tab_exec[c_inst].kdat.ktyp of
        t_while:exec_while;
        t_if:exec_if;
        t_read:exec_while;
      end;
    t_ret:inc(c_inst);
    t_ident:exec_affect;
  end;
end;

procedure exec_proc;
var
  sav_a,sav_e,sav_i,x:integer;
begin
  sav_a:=a_ident;
  sav_e:=c_inst;
  sav_i:=c_ident;
  c_inst:=tab_exec[c_inst].proc_adr;
  x:=tab_exec[c_inst].vdat.proc_org;
  exec_data(c_inst+1,x);
  c_inst:=x;
  x:=tab_exec[c_inst].vdat.proc_fin;
  while c_inst<=x do
    exec_inst;
  a_ident:=sav_a;
  c_inst:=sav_e;
  c_ident:=sav_i;
  inc(c_inst);
end;

procedure exec_prog;
begin
  a_ident:=0;
  c_ident:=0;
  c_inst:=1;
  exec_data(2,tab_exec[1].prog_adr);
  c_inst:=tab_exec[1].prog_adr;
  while c_inst<=ptr_e do
    exec_inst;
end;

procedure askfile;
var
  f,h:boolean;
  ch,rep_on:string[1];   {pour avoir chaine vide}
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
        assign(ftree,'arbre.der');
        rewrite(ftree);
        cniv:=0;
        nftree:=0;
        bloc_niv:=0;
        ptr_i:=0;ptr_o:=0;ptr_c:=0;
        ptr_e:=0;
        init_analyse;
        writeln;
        write('Voulez vous lister l''arbre de derivation (O/N) [<CR>="O"] : ');
        readln(rep_on);
        if rep_on='' then
            rep_on:='o';
        if upcase(rep_on[1]) in ['O','N'] then
            init_view_tree;
        writeln;
        if count_err>0 then
            writeln('Le code obtenu ne peut pas etre execute...(Good Bye)')
          else
            begin
              write('Appuyer sur <RETURN> pour commencer l''execution...');
              readln;
              writeln('Go...');
              exec_prog;
            end;
        close(ftree);
      end;
end;

BEGIN
  writeln;
  askfile;
END.