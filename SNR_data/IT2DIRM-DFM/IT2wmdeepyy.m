function yy=IT2wmdeepyy(mm,system,xx)
%IT2DFM
% Compute the output of fuzzy system with zb and ranges for input xx.
zb=system.zb;
ranges=system.ranges;
exapp=xx;
[numSamples,m]=size(exapp);
numInput=m;
numCells=1;
for i=1:numInput
fnCounts(i)=mm;
ranges(i,1) = min(min(exapp(:,i)),min(ranges(i,1)));
ranges(i,2) = max(min(exapp(:,i)),max(ranges(i,2)));
numCells=numCells * fnCounts(i);
end;
allGrades_matrixU=[];
allGrades_matrixL=[];
for k = 1:numSamples
for i = 1:numInput
numFns = fnCounts(i);
for nthFn = 1:numFns
[gradeU,gradeL]= IT2meb2(numFns,nthFn,exapp(k,i),ranges(i,1),ranges(i,2));
GradesU(i,nthFn) = gradeU;
GradesL(i,nthFn) = gradeL;
end
end

%以下部分用于生成各个输入变量在不同模糊集上的隶属度值的乘积的各种组合
dd=[];
for i = 1:numInput
numFns = fnCounts(i);
dd=[dd;1:1:numFns];%这里每一行作为一个数组；便于书写，如果长度不一，可以直接复制给下面的aaa元胞数组
end
nx=size(dd,1);   
for i=1:nx
[aaa{i} ]=sort_change( dd(i,:) );
end
xxx=1 ; %行数
yyy=[];
global nnn;    %组合序号
nnn=1;
global zuhe;   %存放所有组合
zuhe={};
temp=zeros(1,nx); 
for i=aaa{xxx}
if nx==1
zuhe{i}=1;
else
yyy(xxx)=i;
diedai(aaa, xxx,  nx, yyy);
end
end
%以上部分用于生成各个输入变量在不同模糊集上的隶属度值的乘积的各种组合

allGrades_vectorU=[];    
allGrades_vectorL=[];  
for j=1:numCells
allGradesU=1;
allGradesL=1;
for i=1:numInput
allGradesU=allGradesU*GradesU(i,zuhe{j}(i));
allGradesL=allGradesL*GradesL(i,zuhe{j}(i));
end
allGrades_vectorU=[allGrades_vectorU allGradesU];
allGrades_vectorL=[allGrades_vectorL allGradesL];
end
%Type-reduction
zb_L=zb(1:length(zb)/2);
zb_U=zb(length(zb)/2+1:end);
Y=[zb_L zb_U];
F=[allGrades_vectorL' allGrades_vectorU'];
[yL,yR,L,R]=t2f_TR_BMM(allGrades_vectorL,allGrades_vectorU,zb_L,zb_U);
%[yL,yR,L,R]=t2f_TR_BMM1(F,Y);
yy(k,1)=(yL+yR)/2;
end % endfor k