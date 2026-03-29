function y=measurement_functiona1(x,net,u)
a1=x;
a2=net.a2;
for i=1:length(a1)
    if a1(i)<1
        a1(i)=1;
    end
end
for i=1:length(a2)
    if a2(i)>1
        a2(i)=1;
    end
end
net.a1=a1;
net.a2=a2;
[out ,yll1,yuu1, net]=evalnf1(net,u,u);
y=out;
end