function y=measurement_function(x,net,u)
alpha=x;
net.alpha=alpha;
[out, net]=evalnf1(net,u,u);
y=out;
end