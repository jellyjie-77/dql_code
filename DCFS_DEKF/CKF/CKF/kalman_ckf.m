function net=kalman_ckf(net,u,T,e,R,Q);

nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
r=net.r;
f=net.f;
f1=net.f1;
F=net.F;
P=net.P;
Dalpha=net.alpha;
[xkk1,Pkk1] = Predict(Dalpha,P,Q);
[xkk,Pkk] = Update(u,net,xkk1,Pkk1,T,R);
net.alpha= xkk;
net.P=Pkk;





