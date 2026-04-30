program testab;
var
  a:array[0..99] of integer;
  k:integer;
procedure pause;
var
  c:char;
begin
  k:=k+1;
  if k>20 then
      begin
        k:=1;
        c:=' ';
        while not((c='c') or (c='C')) do
        begin
          write('Taper ''C''+<RETURN> pour continuer... ');
          read(c)
        end
      end
end;
procedure filltab;
var
  i,j:integer;
begin
  i:=0;
  while i<=9 do
  begin
    j:=0;
    while j<=9 do
    begin
      pause;
      write(i*10+j,' => ',(9-i)*10+9-j);
      a[(9-i)*10+9-j]:=i*10+j;
      j:=j+1
    end;
    i:=i+1
  end
end;
procedure prntab;
var
  i:integer;
begin
  i:=0;
  while i<=99 do
  begin
    pause;
    write('a[',i,']= ',a[-a[i]+99]);
    i:=i+1
  end
end;
begin
  k:=0;
  filltab;
  prntab
end.
