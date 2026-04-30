program testasm;
var
  i,j,k:integer;
  x,y,z:char;
begin
  write('debut',' .. ','fin');
  i:=1;
  j:=2;
  k:=3;
  write(i,' , ',j,' , ',k);
  x:='a';
  y:='b';
  z:='c';
  write(x+y+z);
  x:='x';
  y:='y';
  z:='z';
  write('x+y+z=',x+y+z);
  write('i=',i,' j=',j);
  if i=j then
      write('i=j');
  if i<>j then
      write('i<>j');
  if i<j then
      write('i<j');
  if i>j then
      write('i>j');
  if i<=j then
      write('i<=j');
  if i>=j then
      write('i>=j');
  k:=i;i:=j;j:=k;
  write('i=',i,' j=',j);
  if i=j then
      write('i=j');
  if i<>j then
      write('i<>j');
  if i<j then
      write('i<j');
  if i>j then
      write('i>j');
  if i<=j then
      write('i<=j');
  if i>=j then
      write('i>=j');
  write('x=',x,' y=',y);
  if x=y then
      write('x=y');
  if x<>y then
      write('x<>y');
  if x<y then
      write('x<y');
  if x>y then
      write('x>y');
  if x<=y then
      write('x<=y');
  if x>=y then
      write('x>=y');
  z:=x;x:=y;y:=z;
  write('x=',x,' y=',y);
  if x=y then
      write('x=y');
  if x<>y then
      write('x<>y');
  if x<y then
      write('x<y');
  if x>y then
      write('x>y');
  if x<=y then
      write('x<=y');
  if x>=y then
      write('x>=y');
  write('x=',x,' y=',y);
  if not(x=y) then
      write('!x=y');
  if not(x<>y) then
      write('!x<>y');
  if not(x<y) then
      write('!x<y');
  if not(x>y) then
      write('!x>y');
  if not(x<=y) then
      write('!x<=y');
  if not(x>=y) then
      write('!x>=y');
  if (x=y) and (x<>y) then
      write('erreur and');
  while (x=y) and (x<>y) do
      write('erreur while');
  write('fin')
end.
