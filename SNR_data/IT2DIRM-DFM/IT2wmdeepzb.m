function system=IT2wmdeepzb(mm,xx,y)
%IT2DIRM-DFM
% Train fuzzy system with input xx and output y to get zb and ranges,
% where zb is the c(j1....jm)in FS (7) and ranges is the endpoints in (11).
alfa=0.5;
beta=0.5;
extra=[xx,y];
[numSamples,m]=size(extra);
numInput=m-1;
numCells = 1; % number of regions (cells)
for i=1:numInput
fnCounts(i)=mm;
end
ranges = zeros(numInput,2);
for i = 1:numInput
ranges(i,1) = min(extra(:,i));
ranges(i,2) = max(extra(:,i));
numCells=numCells * fnCounts(i);
end
allGrades_matrixU=[];
allGrades_matrixL=[];
for k = 1:numSamples
for i = 1:numInput
numFns = fnCounts(i);
for nthFn = 1:numFns
[gradeU,gradeL]= IT2meb2(numFns,nthFn,extra(k,i),ranges(i,1),ranges(i,2));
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
allGrades_matrixU=[allGrades_matrixU;allGrades_vectorU];
allGrades_matrixL=[allGrades_matrixL;allGrades_vectorL];
end % endfor k
allGrades_matrix=[];
allGrades_matrix=[alfa*allGrades_matrixL beta*allGrades_matrixU];
options = optimoptions('lsqlin','Algorithm','trust-region-reflective','Display','off');
A_L=eye(size(allGrades_matrix,2)/2);
A_U=-eye(size(allGrades_matrix,2)/2);
A=[A_L A_U];
B=zeros(size(allGrades_matrix,2)/2,1);
%[zb,~,~,~,~,~] = lsqlin(allGrades_matrix,y,[],[],[],[],min(y)*ones(size(allGrades_matrix,2),1),(max(y)+0.00000001)*ones(size(allGrades_matrix,2),1),[],options);%add 0.00000001 to avoid lower/upper bounds being equal
[zb,~,~,~,~,~] = lsqlin(allGrades_matrix,y,A,B,[],[],min(y)*ones(size(allGrades_matrix,2),1),(max(y)+0.00000001)*ones(size(allGrades_matrix,2),1),[]);%add 0.00000001 to avoid lower/upper bounds being equal
system.zb=zb;
system.ranges=ranges;