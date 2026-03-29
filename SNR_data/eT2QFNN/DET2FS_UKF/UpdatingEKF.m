function SYST=UpdatingEKF(net,u,T,SYST,R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd)
    net.P=SYST.P;
    net.Pa1=SYST.a1;
    net.Pa2=SYST.a2;
    net.Pd=SYST.Pd;
    net.Pm=SYST.Pm;
    net.a1=SYST.a1;
    net.a2=SYST.a2;
    net.d=SYST.d;
    net.m=SYST.m;
    net.alpha=SYST.alpha;
    for i=1:length(T)
        if nums_input==2
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:),u(i,:));
        elseif nums_input==3
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:,:),u(i,:,:));
        else
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:,:,:),u(i,:,:,:));
        end
        if nums_input==2
            net=kalman_ukf(net,u(i,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        elseif nums_input==3
            net=kalman_ukf(net,u(i,:,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        else
            net=kalman_ukf(net,u(i,:,:,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise 
        end
        for jj=1:length(net.a1)
            if net.a1(jj)>2
                net.a1(jj)=2;
            end
            if net.a2(jj)<0.5
                net.a2(jj)=0.5;
            end
        end
        SYST=net;
        Output.Ye=out';
    end
end