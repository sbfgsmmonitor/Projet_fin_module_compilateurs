program calcfact;
var
  f,e,m,i,x:integer;
procedure fact;
var
  n:integer;
begin
  if f=0 then
      begin
        f:=1;
        e:=0
      end
    else
      begin
        n:=f;
        f:=f-1;
        fact;
        while 32767 div f<n do
        begin
          f:=f div 10;
          e:=e+1
        end;
        f:=f*n
      end
end;

begin
  f:=-2;
  while f<>-1 do
  begin
    while (f<-1) or (f>128) do
    begin
      write('Entrer nombre (0..128,fin=-1) : ');
      read(f)
    end;
    if f>=0 then
        begin
          fact;
          m:=0;
          i:=1;
          if e>0 then
              while f>=10 do
              begin
                x:=f-(f div 10)*10;
                if i>0 then
                    begin
                      m:=x*i+m;
                      if i<1000 then
                          i:=i*10
                        else
                          i:=-1
                    end
                  else
                    m:=x*1000+m div 10;
                f:=f div 10;
                e:=e+1
              end;
          write(f,'.',m,' e+',e);
          f:=-2
        end
  end
end.