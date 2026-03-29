function net=kalman_ckf(net,u,T,e,R,Q);

nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
rl=net.rl;
ru=net.ru;
f=net.f;
fl=net.fl;
fu=net.fu;
F_L=net.F_L;
F_U=net.F_U;
P=net.P;
Dalpha=net.alpha;
[xkk1,Pkk1] = Predict(Dalpha,P,Q);
[xkk,Pkk] = Update(u,net,xkk1,Pkk1,T,R);
net.alpha= xkk;
net.P=Pkk;





