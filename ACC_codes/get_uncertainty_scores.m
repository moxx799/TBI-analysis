function uncertainty_score = get_uncertainty_scores(selected_ids,preds,cs,ML,CL,P)


for i=1:length(selected_ids)
    id=selected_ids(i);
    nn=knnsearch(cs,cs(i,:),'K',P+1);
    Pnn=nn(2:end);
    ent_a=entropy(uint8(preds(Pnn)));
    ml_a=0;
    cl_a=0;
    vl_ml_a=0;
    vl_cl_a=0;
    if ismember(id,[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (ml_a==0 | k<numel(ML)) 
            if ismember(id,ML{k})
                ml_a=length(ML{k})-1;
                preds_ml=preds(ML{k});
                vl_ml_a=sum(preds_ml~=preds(id));
            end
            k=k+1;
        end
    end
    if ismember(id,[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
        k=1;
        while (cl_a==0 | k<numel(CL)) 
            if ismember(id,CL{k})
                cl_a=length(CL{k})-1;
                preds_cl=preds(CL{k});
                vl_cl_a=sum(preds_cl==preds(id));
            end
            k=k+1;
        end
    end
%     if isKey(ML_map,num2str(id))
%         ids_ml=ML_map(num2str(id));
%         ml_a=length(ids_ml);
%         for j=1:ml_a
%             if preds(ids_ml(j))~=preds(id)
%                 vl_ml_a=vl_ml_a+1;
%             end
%         end
%     end
%     if isKey(CL_map,num2str(id))
%         ids_cl=CL_map(num2str(id));
%         cl_a=length(ids_cl);
%         for j=1:cl_a
%             if preds(ids_cl(j))==preds(id)
%                 vl_cl_a=vl_cl_a+1;
%             end
%         end
%     end
    uncertainty_score(i)=ent_a+(vl_ml_a+vl_cl_a)/(ml_a+cl_a+1);
end

end

