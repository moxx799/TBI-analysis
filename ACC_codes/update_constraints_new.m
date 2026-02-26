function [ML_full,CL_full]=update_constraints_new(ML,CL, ML_new,CL_new)
 %ML update
 %start with old ML and CL : size(ML)=size(CL)
 
 ml_id=1;
 cl_id=1;
 %use new ids for ML and CL
 k_ml=[];
 k_cl=[];
 for i=1:numel(ML)
    pairs_ml=cell2mat(ML(i));
    pairs_cl=cell2mat(CL(i));
    %if match of ML_new and ML
    found=0;
    pairs_ml_match=[];
    pairs_cl_match=[];
    if any(ismember(pairs_ml,[ML_new{:}]))
        %find the match
        found=1;
        for k=1:numel(ML_new)
            if ismember(pairs_ml,[ML_new{k}])
                k_ml=[k_ml;k];
                pairs_ml_match=[pairs_ml_match;cell2mat(ML_new(k))];
            end
        end
    end
    if any(ismember(pairs_ml,[CL_new{:}]))
        %find the match
        found=1;
        for k=1:numel(CL_new)
            if ismember(pairs_ml,[CL_new{k}])
                k_cl=[k_cl;k];
                pairs_cl_match=[pairs_cl_match;cell2mat(CL_new(k))];
            end
        end
    end
    if any(ismember(pairs_cl,[ML_new{:}]))
        %find the match
        found=1;
        for k=1:numel(ML_new)
            if ismember(pairs_cl,[ML_new{k}])
                k_ml=[k_ml;k];
                pairs_ml_match=[pairs_ml_match;cell2mat(ML_new(k))];
            end
        end
    end
    if any(ismember(pairs_cl,[CL_new{:}]))
        %find the match
        found=1;
        for k=1:numel(CL_new)
            if ismember(pairs_cl,[CL_new{k}])
                k_cl=[k_cl;k];
                pairs_cl_match=[pairs_cl_match;cell2mat(CL_new(k))];
            end
        end
    end
    ML_full{ml_id}=horzcat(pairs_ml_match,pairs_ml);
    CL_full{cl_id}=horzcat(pairs_cl_match,pairs_cl);
    ml_id=ml_id+1;
    cl_id=cl_id+1;
 end
 
 %use remaining ML_new
 ids_ml_left=setdiff(1:numel(ML_new),k_ml);
 ids_cl_left=setdiff(1:numel(CL_new),k_cl);
 
for i=1:length(ids_ml_left)
    pairs_ml=cell2mat(ML_new(ids_ml_left(i)));
    %find if matching in CL_new
    if any(ismember(pairs_ml,[CL_new{:}]))
        %find the match
        for k=1:numel(CL_new)
            if ismember(pairs_ml,[CL_new{k}])
                k_=k;
                k_cl=[k_cl;k];
                pairs_cl_match=cell2mat(CL_new(k));
            end
        end
        ML_full{ml_id}=pairs_ml;
        CL_full{cl_id}=pairs_cl_match;
        ml_id=ml_id+1;
        cl_id=cl_id+1;
    else
        ML_full{ml_id}=pairs_ml;
        CL_full{cl_id}=[];
        ml_id=ml_id+1;
        cl_id=cl_id+1;
    end
   
end

%remaining CL
ids_cl_left=setdiff(1:numel(CL_new),k_cl);

for i=1:length(ids_cl_left)
    pairs_cl=cell2mat(CL_new(ids_cl_left(i)));
    pairs_ml=[];
    ML_full{ml_id}=pairs_ml;
    CL_full{cl_id}=pairs_cl;
    ml_id=ml_id+1;
    cl_id=cl_id+1;
end

end
  


