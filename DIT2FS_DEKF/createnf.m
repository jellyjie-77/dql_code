function net=createnf(nip,noo,nmf)
Index=0;
for i1=1:nip
    for i2=i1+1:nip
        if i1==i2
            1;
        else
            for j1=1:nmf(i1)
                for j2=1:nmf(i2)
                    Index=Index+1;%rule index is constructed
                end
            end
        end
    end
end

ii(1:nip)=1;

for i=1:nip
    for j=i+1:nip
        ii(i)=ii(i)*nmf(j);
    end
end

nmf1=nmf(end:-1:1);

iii(1:nip)=1;

for i=1:nip
    for j=i+1:nip
        iii(i)=iii(i)*nmf1(j);
    end
end

iii=iii(end:-1:1);

Index=1;

%this for loop construct the combination of all rules
for i=1:nip
    Index=1;
    for hhh=1:iii(i)
        for j=1:nmf(i)

            for k=1:ii(i)
                M(Index,2*i-1)=i;%name of input variables
                M(Index,2*i)=j;%name of membership functions for every input variable
                Index=Index+1;
            end
        end
    end
end

Index=Index-1;

net=struct('alpha',zeros(2*Index,noo),'numberofMFs',nmf,'numofinput',nip,...
    'f',zeros(nip,max(nmf)),'numofoutput',noo,'F_L',zeros(Index,1),'F_U',zeros(Index,1),...
    'rl',zeros(Index,1),'ru',zeros(Index,1),'f1',zeros(Index,1),'fu',zeros(Index,1),'M',M);