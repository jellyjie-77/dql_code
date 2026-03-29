function net=kalman(net,e,R,Q)

nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
r=net.r;
f=net.f;
f1=net.f1;
F=net.F;

P=net.P;
dalpha=r;%对Mamdani模糊规则的后件部分求导
Dalpha=dalpha';
H=Dalpha;
L=P*H'*(H*P*H'+R)^(-1);
P=P-L*H*P+Q;
d11=L*e;%对参数c(j1...jm)的估计

%以下为各参数最终的状态估计
alpha=alpha+d11;

%reserve  parameters
net.alpha=alpha;
net.P=P;

