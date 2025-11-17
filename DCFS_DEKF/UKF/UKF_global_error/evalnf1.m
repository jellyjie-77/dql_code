function [y1,yl,yu,net]=evalnf1(net,u,yi1)
%This function implement TSK/A2-C0 fuzzy model's output (lower/upper membership function evalution)
nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
Index=1;
m1=net.m;
for i=1:length(nimf)
    for j=1:nimf(i)
        a1=net.a1(Index);
        a2=net.a2(Index);
        d=net.d(Index);
        m=m1(Index);
        [fl(i,j) fu(i,j)]=elips2(u(i),m,d,a1,a2);%计算每个输入变量的上下限隶属函数值
%         fl(i,j)=temp(1);
%         fu(i,j)=temp(2);
        f1l(Index)=fl(i,j);
        f1u(Index)=fu(i,j);
        Index=Index+1;
    end
end
Index=1;

sa=size(M);
ca=sa(2);
ra=sa(1);
rl=ones(ra,1);
for j=1:ra
    for i=1:2:ca
        rl(Index)=rl(Index)*fl(M(Index,i),M(Index,i+1));%下限点火强度的隶属度连乘
    end
    Index=Index+1;
end

Index=1;
ru=ones(ra,1);
for j=1:ra
    for i=1:2:ca
        ru(Index)=ru(Index)*fu(M(Index,i),M(Index,i+1));%上限点火强度的隶属度连乘
    end
    Index=Index+1;
end

B=sum(rl)+sum(ru);
B=B/(B^2+0.000000001);%添加0.000000001的误差波动项？why-(real reason is to avoid dividing by zero)
sa=size(alpha);
ca=sa(2);
ra=sa(1);
F=alpha(:,1);
for i=1:ca-1
    F=F+alpha(:,i+1)*yi1(i);%calculate each of fuzzy rule's ouput
end

y1=sum(B*(rl+ru).*F);%the final output of T2fls fuzzy system
yl=sum(B*(rl).*F);%the final lower output of T2fls fuzzy system
yu=sum(B*(ru).*F);%the final upper output of T2fls fuzzy system
net.F=F;
net.B=B;
net.rl=rl;
net.ru=ru;
net.fu=fu;
net.fl=fl;
net.f1l=f1l';
net.f1u=f1u';