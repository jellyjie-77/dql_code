function y=measurement_function(x,net,u)
alpha=x;
net.alpha=alpha;
[out, net]=QMF(net,u,u);
y=out;
end