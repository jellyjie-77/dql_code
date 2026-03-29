function [yl yu]=elips2(t,m,d,a1,a2)

if a1<1
    error('Wrong number for a1');
    a1
end

if a2>1
    error('Wrong number for a2');
    a2
end

if t<m-d || t>m+d
    yl=0;
    yu=0;
else
    yu=(1-abs((t-m)/d).^(a1)).^(1/a1);
    yl=(1-abs((t-m)/d).^(a2)).^(1/a2);
end