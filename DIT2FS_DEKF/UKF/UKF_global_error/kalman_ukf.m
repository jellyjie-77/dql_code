function net=kalman_ukf(net,u,T,R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd)
% This function adapts a neuro fuzzy system for Identification or control
% of a plant
%
% syntax of this function is
% net=adapt1(net,u,J,eta1,eta2);
% where
%       net is the neuro fuzzy net we want to adapt
%       u is the input to the system
%       J is the multiplier for error误差乘数
%       eta1 is training rate of input part
%       eta2 is training rate of anticedent part

%nip=net.numofinput;
%nimf=net.numberofMFs;
alpha=net.alpha;
%M=net.M;
%B=net.B;
m=net.m;
%rl=net.rl;
%ru=net.ru;
%fu=net.fu;
%fl=net.fl;
%f1l=net.f1l;
%f1u=net.f1u;
%F=net.F;
a1=net.a1;
a2=net.a2;
d=net.d;
P=net.P;
Pa1=net.Pa1;
Pa2=net.Pa2;
Pm=net.Pm;
Pd=net.Pd;
%zu=B*ru;%上限点火强度
%zl=B*rl;%下限点火强度
Dalpha=[];
for i=1:size(alpha,2)
    Dalpha=[Dalpha;alpha(:,i)];%将omga和bias展开成向量形式（列向量）
end
state.X=Dalpha;
state.P=P;
state.Qk=Q;
state.R=R;
%[n,~] = size(Dalpha);
%Dalpha_decenter = Dalpha- ones(n,1) * mean(Dalpha);
%P =Dalpha_decenter'*Dalpha_decenter/(n-1);
msmt.Z=T;
model.net=net;
model.u=u;
model.msmtf=@(net,u)measurement_function(net,u);
[state_C,~]=UKF(state,msmt,model);
Dalpha=state_C.X;
P=state_C.P;
la1=size(alpha,1);
for i=1:size(alpha,2)
    alpha1(:,i)=Dalpha((i-1)*la1+1:i*la1,1);
end
alpha=alpha1;
clear state.X state.P state.Qk state.R model.msmtf;
state.R=Ra1;
state.Qk=Qa1;
state.X=a1;
state.P=Pa1;
model.msmtf=@(net,u)measurement_function(net,u);
[state_Ca1,~]=UKF(state,msmt,model);
a1=state_Ca1.X;
clear state.X state.P state.Qk state.R model.msmtf;
state.R=Ra2;
state.Qk=Qa2;
state.X=a2;
state.P=Pa2;
model.msmtf=@(net,u)measurement_function(net,u);
[state_Ca2,~]=UKF(state,msmt,model);
a2=state_Ca2.X;
clear state.X state.P state.Qk state.R model.msmtf;
state.R=Rm;
state.Qk=Qm;
state.X=m;
state.P=Pm;
model.msmtf=@(net,u)measurement_function(net,u);
[state_Cm, ~]=UKF(state,msmt,model);
m=state_Cm.X;
clear state.X state.P state.Qk state.R model.msmtf;
state.R=Rd;
state.Qk=Qd;
state.X=d;
state.P=Pd;
model.msmtf=@(net,u)measurement_function(net,u);
[state_Cd, ~]=UKF(state,msmt,model);
d=state_Cd.X;

for i=1:length(a1)
    if a1(i)<1
        a1(i)=1;
    end
    if a2(i)>1
        a2(i)=1;
    end
end   
net.a1=a1;
net.a2=a2;
net.m=m;
net.d=d;
net.alpha=alpha;
net.P=P;





