function net=kalman_ukf(net,u,T,e,R,Q)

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
state.X=Dalpha;
state.P=P;
state.Qk=Q;
state.R=R;
msmt.Z=T;
model.net=net;
model.u=u;
model.msmtf=@(x,net,u)measurement_function(x,net,u);
[state_C,~]=UKF(state,msmt,model);
Dalpha=state_C.X;
P=state_C.P;
net.alpha=Dalpha;
net.P=P;





