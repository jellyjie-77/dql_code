nums_input=2;
nums_output=1;
nums_membership=[];
mm=[3,3];%nums of fuzzy membership function for each input variables
for i=1:nums_input
nums_membership=[nums_membership,mm(i)];
end
net=createnf(nums_input,nums_output,nums_membership);
