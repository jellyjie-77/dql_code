function system=wmdeepzb(mm,xx,y)
% Train fuzzy system with input xx and output y to get zb and ranges,
% where zb is the c(j1....jm)in FS (7) and ranges is the endpoints in (11).
extra=[xx,y];
[numSamples,m]=size(extra);
numInput=m-1;
for i=1:numInput
fnCounts(i)=mm;
end;

ranges = zeros(numInput,2);
activFns = zeros(numInput,2);
activGrades = zeros(numInput,2); 
searchPath = zeros(numInput,2); 
numCells = 1; % number of regions (cells)
for i = 1:numInput
ranges(i,1) = min(extra(:,i));
ranges(i,2) = max(extra(:,i));
numCells = numCells * fnCounts(i);
end;
baseCount(1)=1;
for i=2:numInput
baseCount(i)=1;
for j=2:i
baseCount(i)=baseCount(i)*fnCounts(numInput-j+2);
end;
end;

% Generate rules for cells covered by data 
zb = zeros(1,numCells); % THEN part centers of generated rules
ym = zeros(1,numCells);
for k = 1:numSamples
for i = 1:numInput
numFns = fnCounts(i);
nthActive = 1;
for nthFn = 1:numFns
grade = meb2(numFns,nthFn,extra(k,i),ranges(i,1),ranges(i,2));
if grade > 0
activFns(i,nthActive) = nthFn;
activGrades(i,nthActive) = grade;
nthActive = nthActive + 1;
end;
end; % endfor nthFn
end; % endfor i 
for i=1:numInput
if activGrades(i,1) >= activGrades(i,2)
searchPath(i,1)=activFns(i,1);
searchPath(i,2)=activGrades(i,1);
else
searchPath(i,1)=activFns(i,2);
searchPath(i,2)=activGrades(i,2);
end;
end;
indexcell=1;
grade=1;
for i=1:numInput
grade=grade*searchPath(i,2);
indexcell=indexcell+(searchPath(numInput-i+1,1)-1)*baseCount(i);
end;
ym(indexcell)=ym(indexcell)+grade;
zb(indexcell)=zb(indexcell)+extra(k,numInput+1)*grade;
end; % endfor k
for j=1:numCells
if ym(j) ~= 0
zb(j)=zb(j)/ym(j);
end;
end;


% Extrapolate the rules to all the cells 
for i=1:numInput-1
baseCount(i)=1;
for j=1:i
baseCount(i)=baseCount(i)*fnCounts(numInput-j+1);
end;
end;

ct=1;
zbb = zeros(1,numCells);
ymm = zeros(1,numCells);
while ct > 0
ct=0;
for s=1:numCells
if ym(s) == 0
ct=ct+1;
end;
end;
for s=1:numCells
if ym(s) == 0
s1=s;
index = ones(1,numInput);
for i=numInput-1:-1:1
while s1 > baseCount(i)
s1=s1-baseCount(i);
index(numInput-i)=index(numInput-i)+1;
end;
end;
index(numInput)=s1;
zbnum=0;
for i=1:numInput-1
if index(i) > 1
zbb(s)=zbb(s)+zb(s-baseCount(numInput-i));
ymm(s)=ymm(s)+ym(s-baseCount(numInput-i));
zbnum=zbnum+sign(ym(s-baseCount(numInput-i)));
end;
if index(i) < fnCounts(i)
zbb(s)=zbb(s)+zb(s+baseCount(numInput-i));
ymm(s)=ymm(s)+ym(s+baseCount(numInput-i));
zbnum=zbnum+sign(ym(s+baseCount(numInput-i)));
end;
end;
if index(numInput) > 1
zbb(s)=zbb(s)+zb(s-1);
ymm(s)=ymm(s)+ym(s-1);
zbnum=zbnum+sign(ym(s-1));
end;
if index(numInput) < fnCounts(numInput)
zbb(s)=zbb(s)+zb(s+1);
ymm(s)=ymm(s)+ym(s+1);
zbnum=zbnum+sign(ym(s+1));
end;
if zbnum >= 1
zbb(s)=zbb(s)/zbnum;
ymm(s)=ymm(s)/zbnum;
end;
end; % endif ym
end; % endfor s
for s=1:numCells
if ym(s) == 0 & ymm(s) ~= 0
zb(s)=zbb(s);
ym(s)=ymm(s);
end;
end;
end; % endwhile ct
system.zb=zb;
system.ranges=ranges;

