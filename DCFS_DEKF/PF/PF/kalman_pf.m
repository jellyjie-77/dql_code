function net=kalman_pf(net,u,T,e,R,Q)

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
%state.X=Dalpha;
%state.P=P;
%state.Qk=Q;
%state.R=R;

Filter_parameter.PF.P_ini =P;
Filter_parameter.PF.Q =Q;
Filter_parameter.PF.R = R;
Filter_parameter.Ns =3;%nums of particles
Filter_parameter.PF.X_ini=Dalpha;
Filter_parameter.PF.Z=T;
PFdata= re_entry_PF(Filter_parameter,net,u);



%msmt.Z=T;
%model.net=net;
%model.u=u;
%model.msmtf=@(x,net,u)measurement_function(x,net,u);
%[state_C,~]=UKF(state,msmt,model);
%Dalpha=state_C.X;
Dalpha=PFdata.state;
P=PFdata.Pxx;
net.alpha=Dalpha;
net.P=P;





