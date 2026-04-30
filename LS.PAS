program ls_of_unix;
uses dos;
type
  p_f=^t_f;
  t_f=record
    n:string[12];
    a:byte;
    p:p_f;
  end;
{$v-}
{$b-}
procedure perform_dir(s:string);
var
  fp,p,p1,pp:p_f;
  f:searchrec;
begin
  fp:=nil;
  findfirst(s+'\'+'*.*',anyfile,f);
  while doserror<>18 do
  begin
    if (f.name<>'.') and (f.name<>'..') then
        begin
          new(p);
          p^.n:=f.name;
          p^.a:=f.attr;
          p1:=fp;
          pp:=nil;
          while (p1<>nil) and (p1^.n<p^.n) do
          begin
            pp:=p1;
            p1:=p1^.p;
          end;
          if p1=nil then
              begin
                if pp=nil then
                    fp:=p
                  else
                    pp^.p:=p;
                p^.p:=nil;
              end
            else
              if pp=nil then
                  begin
                    p^.p:=fp;
                    fp:=p;
                  end
                else
                  begin
                    p^.p:=pp^.p;
                    pp^.p:=p;
                  end;
        end;
    findnext(f);
  end;
  p:=fp;
  while p<>nil do
  begin
    write(s+'\'+p^.n);
    if p^.a=directory then
        writeln('\*.*')
      else
        writeln;
    p:=p^.p;
  end;
  while fp<>nil do
  begin
    p:=fp;
    fp:=p^.p;
    if p^.a=directory then
        perform_dir(s+'\'+p^.n);
    dispose(p);
  end;
end;

begin
  perform_dir('');
end.
