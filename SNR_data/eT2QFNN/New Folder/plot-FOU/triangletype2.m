%% triangletype2.m

%% Computes upper and lower membership functions for a Gaussian
%% primary membership functions with uncertain means.

function [u,l,xx]=triangletype2(x,P)

m=P(:,1);
sigma1=min([P(:,2),P(:,3)]);
sigma2=max([P(:,3),P(:,2)]);

L=length(x);

u=[];
l=[];

for i=1:L
if (x(i)>=m & x(i)<=m+sigma1)|(x(i)<m & x(i)>=m-sigma1)
sigmau1=(sigma1-abs(x(i)-m))/sigma1; 
else
sigmau1=0; 
end
if (x(i)>=m & x(i)<=m+sigma2)|(x(i)<m & x(i)>=m-sigma2)
sigmau2=(sigma2-abs(x(i)-m))/sigma2; 
else
sigmau2=0; 
end


u=[u,max([sigmau1,sigmau2])];
l=[l,min([sigmau1,sigmau2])];
end

xx=x;
