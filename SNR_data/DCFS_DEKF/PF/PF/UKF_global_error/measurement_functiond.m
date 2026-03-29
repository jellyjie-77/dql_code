function y=measurement_functiond(x,net,u)
net.d=x;
[out ,yll1,yuu1, net]=evalnf1(net,u,u);
y=out;
end