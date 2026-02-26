function [ml_vals,cl_vals] = percent_constrained(preds,ML,CL)
% How what percentage of constraints are fullfilled
ml_vals=0;
cl_vals=0;
len_ML=0;
len_CL=0;

for i=1:length(ML)
    ids_ml=ML{i};
    ids_cl=CL{i};
    preds_ml=preds(ids_ml);
    preds_cl=preds(ids_cl);
    if ~isempty(ids_ml)
        ml_val=sum(preds_ml==max(preds_ml))/length(ids_ml);
        len_ML=len_ML+1;
    else
        ml_val=0;
    end
    if ~isempty(ids_cl)
        cl_val=length(unique(preds_cl))/length(ids_cl);
        len_CL=len_CL+1;
    else
        cl_val=0;
    end
    ml_vals=ml_vals+ml_val;  
    cl_vals=cl_vals+cl_val;
%     len_ML=len_ML+length(ids_ml);
%     len_CL=len_CL+length(ids_cl);
end

ml_vals=ml_vals/len_ML;
cl_vals=cl_vals/len_CL;
end

