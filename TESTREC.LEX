program recur;
var
  i:integer;
procedure call;
var
  j:integer;
begin
  i:=i+1;
  j:=i;
  if i<10 then
      call;
  write(j)
end;
begin
  write('Test des appels r‚cursifs');
  i:=0;
  call;
  write('Le meme resultat que Turbo pascal 5 (l''arbitre)')
end.
