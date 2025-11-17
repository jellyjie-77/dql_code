function system=wmdeepzb(mm,xx,y)
% Train fuzzy system with input xx and output y to get zb and ranges,
% where zb is the c(j1....jm)in FS (7) and ranges is the endpoints in (11).
extra=[xx,y];
[numSamples,m]=size(extra);
numInput=m-1;
numCells = 1; % number of regions (cells)
for i=1:numInput
fnCounts(i)=mm;
end;
ranges = zeros(numInput,2);
for i = 1:numInput
ranges(i,1) = min(extra(:,i));
ranges(i,2) = max(extra(:,i));
numCells=numCells * fnCounts(i);
end;
allGrades_matrix=[];
for k = 1:numSamples
for i = 1:numInput
numFns = fnCounts(i);
for nthFn = 1:numFns
grade = meb2(numFns,nthFn,extra(k,i),ranges(i,1),ranges(i,2));
Grades(i,nthFn) = grade;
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
yyy(xxx)=i;
diedai(aaa, xxx,  nx, yyy);
end
%以上部分用于生成各个输入变量在不同模糊集上的隶属度值的乘积的各种组合

allGrades_vector=[];    
for j=1:numCells
allGrades=1;
for i=1:numInput
allGrades=allGrades*Grades(i,zuhe{j}(i));
end;
allGrades_vector=[allGrades_vector allGrades];
end;
allGrades_matrix=[allGrades_matrix;allGrades_vector];
end; % endfor k
[zb,~,~,~,~,~] = lsqlin(allGrades_matrix,y,[],[],[],[],min(y)*ones(size(allGrades_matrix,2),1),max(y)*ones(size(allGrades_matrix,2),1));
yy=allGrades_matrix*zb;
system.zb=zb;
system.ranges=ranges;








