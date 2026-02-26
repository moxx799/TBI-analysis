function uncertainty_score = get_uncertainty_scores(selected_ids,preds,cs, Q,ML,CL)

Qby2=floor(Q/2);
P=5;

ML_map=map_constraints(ML);
CL_map=map_constraints(CL);

for i=1:length(selected_ids)
    id=selected_ids(i);
    nn=knnsearch(cs,cs(i,:),'K',P+1);
    Pnn=nn(2:end);
    ent_a=entropy(uint8(preds(Pnn)));
    ml_a=0;
    cl_a=0;
    vl_ml_a=0;
    vl_cl_a=0;
    if isKey(ML_map,num2str(id))
        ids_ml=ML_map(num2str(id));
        ml_a=length(ids_ml);
        for j=1:ml_a
            if preds(ids_ml(j))~=preds(id)
                vl_ml_a=vl_ml_a+1;
            end
        end
    end
    if isKey(CL_map,num2str(id))
        ids_cl=CL_map(num2str(id));
        cl_a=length(ids_cl);
        for j=1:cl_a
            if preds(ids_cl(j))==preds(id)
                vl_cl_a=vl_cl_a+1;
            end
        end
    end
    uncertainty_score(i)=ent_a+(vl_ml_a+vl_cl_a)/(ml_a+cl_a+1);
end

end

