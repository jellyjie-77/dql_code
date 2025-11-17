% The following 13 lines generate data file xx for Example 1 (predict
% the Mackey-Glass time-series plus noise). You may use other data 
% file xx and start from load xx.
load xx



for i=113:length(xx)
 for j=1:12
 data(i-112,j)=xx(i+j-12-1);
 end;
end;
save mg_data
