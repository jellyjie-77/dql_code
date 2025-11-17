function y=measurement_functionm(x,net,u)
net.m=x;
[out ,yll1,yuu1, net]=evalnf1(net,u,u);
y=out;
end