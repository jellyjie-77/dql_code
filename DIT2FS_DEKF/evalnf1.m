function [y,net]=evalnf1(net,u,yi1)
%This function implement TSK/A2-C0 fuzzy model's output (lower/upper membership function evalution)
nip=net.numofinput;
nimf=net.numberofMFs;
alpha=net.alpha;
M=net.M;
Index=1;
for i=1:length(nimf)
    for j=1:nimf(i)
        [fu(i,j),fl(i,j)]= IT2meb2(nimf(i),j,u(i),0,1);%计算每个输入变量的上、下隶属函数值
        Index=Index+1;
    end
end
Index=1;

sa=size(M);
ca=sa(2);
ra=sa(1);
rl=ones(ra,1);
ru=ones(ra,1);
for j=1:ra
    for i=1:2:ca
        rl(Index)=rl(Index)*fl(M(Index,i),M(Index,i+1));%下隶属度连乘
        ru(Index)=ru(Index)*fu(M(Index,i),M(Index,i+1));%上隶属度连乘
    end
    Index=Index+1;
end
F_L=alpha(1:length(alpha)/2);
F_U=alpha(length(alpha)/2+1:end);
allGrades_vectorL=[];
allGrades_vectorU=[];  
for j=1:length(rl)
allGrades_vectorL=[allGrades_vectorL rl(j)];
allGrades_vectorU=[allGrades_vectorU ru(j)];
end
[yL,yR,L,R]=t2f_TR_BMM(allGrades_vectorL,allGrades_vectorU,F_L,F_U);
%[yL,yR,L,R]=t2f_TR_BMM1(F,Y);
y=(yL+yR)/2;
%y1=sum(r.*F);%the final output of T2fls fuzzy system
net.F_L=F_L;
net.F_U=F_U;
net.rl=rl;
net.ru=ru;
net.fl=fl;
net.fu=fu;
