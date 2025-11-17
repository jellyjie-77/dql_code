function []=diedai(aaa,xxx,nx,yyy)
   global zuhe
   global nnn
   xxx=xxx+1;;
    for i=aaa{xxx}

        yyy(xxx)=i;
        
        %if length(yyy)-length(unique(yyy))>0
            %continue;
        %end
        if xxx<nx
            diedai(aaa,xxx,nx,yyy);
        end    
        if xxx==nx
            zuhe{nnn}=yyy;
            nnn=nnn+1;   
        end
            
    end   
end