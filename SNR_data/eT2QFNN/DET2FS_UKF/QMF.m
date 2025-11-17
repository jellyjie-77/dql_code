function [y, net]=QMF(net,u,~);
k=1;
x=u;
K=net.K;
I=net.I;
ns=net.ns;
m=net.m;
theta_low=net.theta_low;
theta_up=net.theta_up;
b=net.b;
omega_low=net.omega_low;
omega_up=net.omega_up;
qleft=net.qleft;
qright=net.qright;
M=net.M;
index=net.index;
alpha=net.alpha;
omega_low(:,:,index) = reshape(alpha(1:M*(I+1)),[M I+1]);
omega_up (:,:,index) = reshape(alpha(M*(I+1)+1:2*M*(I+1)),[M I+1]);
qleft                = alpha(2*M*(I+1)+1:2*M*(I+1)+1+(M-1));
qright               = alpha(2*M*(I+1)+1+(M-1)+1:2*M*(I+1)+1+2*(M-1)+1);
m(:,index)           = alpha(2*M*(I+1)+1+2*(M-1)+1+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1);
theta_low(:,:,index) = reshape(alpha(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)),[I ns]);
theta_up(:,:,index)  = reshape(alpha(2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+(I*ns-1)+1:2*M*(I+1)+1+2*(M-1)+1+(I-1)+1+1+2*(I*ns-1)+1),[I ns]);

%% second layer: QMF layer
    for j = 1:K
        for i=1:I
            for r = 1 : ns
                if x(k,i) <= m(i,j)
                    yi(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_low(i,r,j)))));
                    yu(r) = 1/(1+exp(-b*(x(k,i)-m(i,j)+abs(theta_up (i,r,j)))));
                else
                    if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
                        yi(j)=1;
                    else
                        yi(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))));
                    end
                    if isnan(exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))) || isinf(exp(-b*(x(k,i)-m(i,j)-abs(theta_low(i,r,j)))))
                        yu(j)=1;
                    else
                        yu(r) = exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j))))/(1+exp(-b*(x(k,i)-m(i,j)-abs(theta_up (i,r,j)))));
                    end
                end
            end
            Ql(i,j) = (1/ns)*sum(yi);
            Qu(i,j) = (1/ns)*sum(yu);
        end
        
        %% third layer: rule layer
        Ru(j) = prod(Qu(:,j));
        Rl(j) = prod(Ql(:,j));
    end
    sumrurl = (sum(Ru) + sum(Rl));
     %% fourth layer: output layer
    Xe = [1,x(k,:)]';
    for o = 1:M
        for j = 1:K
            phi_low(o,j) = omega_low(o,:,j)*Xe;
            phi_up (o,j) = omega_up (o,:,j)*Xe;
        end
    end
    for o  = 1:M
        yl = ((((1-qleft (o))*Rl*phi_low(o,:)')) + (qleft (o)*Ru*phi_low(o,:)'))/sumrurl;
        yr = ((((1-qright(o))*Rl*phi_up (o,:)')) + (qright(o)*Ru*phi_up (o,:)'))/sumrurl;
        y(k,o) = yl + yr;                           %% REGRESSION OUTPUT
    end