x=[0:0.01:10];
P=[1 5 6];
[u,l,xx]=gausstype2(x,P);
plot2d1(u, l, x)