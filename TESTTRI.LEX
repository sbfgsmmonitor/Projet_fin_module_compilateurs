program test;
var
  a:array[1..10] of integer;
  s:integer;
procedure saisie;
var
  i:integer;
begin
  write('Entrer 10 nombres (0=fin) :');
  i:=1;
  s:=-1;
  while i<=10 do
  begin
    write(i,' => ');
    read(a[i]);
    if a[i]=0 then
        begin
          s:=i-1;
          i:=11
        end;
    i:=i+1
  end;
  if s=-1 then
      s:=10
end;
procedure trie;
var
  i,j,k:integer;
begin
  i:=1;
  while i<s do
  begin
    j:=i+1;
    while j<=s do
    begin
      if a[i]>a[j] then
          begin
            k:=a[i];
            a[i]:=a[j];
            a[j]:=k
          end;
      j:=j+1
    end;
    i:=i+1
  end
end;
procedure affiche;
var
  i:integer;
begin
  i:=1;
  while i<=s do
  begin
    write(i,' => ',a[i]);
    i:=i+1
  end
end;
begin
  saisie;
  write('**** Vous avez introduis ',s,' nombre(s)');
  if s>0 then
      begin
        trie;
        affiche
      end
end.
