program testcrf;
var
  i,k:integer;
procedure p1;
var
  j:integer;
  procedure p11;
  var
    j:integer;
  begin
    j:=1;
    while j<=10 do
    begin
      i:=i+1;
      j:=j+1
    end;
    write('i=',i);
    p1
  end;
begin
  j:=1;
  while j<=k do
  begin
    if k>0 then
        begin
          k:=k-1;
          p11
        end;
    j:=j+1
  end
end;
begin
  write('Ce programme teste les emboitements des procedures ainsi que');
  write('les references crois‚es (et la port‚e,la dur‚e,la visibilit‚');
  write('des variables) ...');
  i:=0;
  k:=10;
  p1;
  write('le resultat doit etre i=100 (Tel que trouv‚ par TURBO 5.0)')
end.
