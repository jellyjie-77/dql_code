function net=kalman(net,e,R,Q)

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
dalpha_L=rl/sum(rl);%对Mamdani模糊规则的后件下部分求导
dalpha_U=ru/sum(ru);%对Mamdani模糊规则的后件下部分求导
Dalpha=[dalpha_L;dalpha_U]';
H=Dalpha;
L=P*H'*(H*P*H'+R)^(-1);
P=P-L*H*P+Q;
d11=L*e;%对参数c(j1...jm)的估计

%以下为各参数最终的状态估计
alpha=alpha+d11;

%reserve  parameters
net.alpha=alpha;
net.P=P;

