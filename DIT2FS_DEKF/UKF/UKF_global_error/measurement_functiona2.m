function y=measurement_functiona2(x,net,u)
a2=x;
a1=net.a1;
for i=1:length(a1)
    if a1(i)<1
        a1(i)=1;
    end
end
for i=1:length(a2)
    if a2(i)>1
        a2(i)=1;
    end
    if a2(i)<0.5
       a2(i)=0.5;
     end
end

net.a2=a2;
net.a1=a1;
[out ,yll1,yuu1, net]=evalnf1(net,u,u);
y=out;
end