function [y1,net]=evalnf1(net,u,yi1)
%This function implement TSK/A2-C0 fuzzy model's output (lower/upper membership function evalution)
nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
Index=1;
for i=1:length(nimf)
    for j=1:nimf(i)
        f(i,j)= meb2(nimf(i),j,u(i),0,1);%计算每个输入变量的隶属函数值
        f1(i,j)=f(i,j);%memorzie the f value by inedx
        Index=Index+1;
    end
end
Index=1;

sa=size(M);
ca=sa(2);
ra=sa(1);
r=ones(ra,1);
for j=1:ra
    for i=1:2:ca
        r(Index)=r(Index)*f1(M(Index,i),M(Index,i+1));%隶属度连乘
    end
    Index=Index+1;
end
F=alpha;
y1=sum(r.*F);%the final output of T2fls fuzzy system
net.F=F;
net.r=r;
net.f1=f1;
