function [uncertainty_score_high, score_ids_high] = get_uncertainty_selected_scores(im,selected_ids,preds,cs,iter,ML,CL,P,output_folder,plotColors)
close all
% ML is ML on whole
for i=1:numel(selected_ids)
    id=cell2mat(selected_ids(i));
    scores=[];
    for j=1:size(id,1)
        nn=knnsearch(cs,cs(id(j),:),'K',P+1);
        Pnn=nn(2:end);
        ent_a=entropy(uint8(preds(Pnn)));
        ml_a=0;
        cl_a=0;
        vl_ml_a=0;
        vl_cl_a=0;
        if ismember(id(j),[ML{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (ml_a==0 | k<numel(ML)) 
                if ismember(id(j),ML{k})
                    ml_a=length(ML{k})-1;
                    preds_ml=preds(ML{k});
                    vl_ml_a=sum(preds_ml~=preds(id(j)));
                end
                k=k+1;
            end
        end
        if ismember(id(j),[CL{:}])%isKey(ML_map,num2str(cluster_ids(j)))
            k=1;
            while (cl_a==0 | k<numel(CL)) 
                if ismember(id(j),CL{k})
                    cl_a=length(CL{k})-1;
                    preds_cl=preds(CL{k});
                    vl_cl_a=sum(preds_cl==preds(id(j)));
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
    if ml_a>0 || cl_a>0 || vl_ml_a>0 || vl_cl_a>0
        i,j
    end
        scores=[scores;ent_a+(vl_ml_a+vl_cl_a)/(ml_a+cl_a+1)];
    end
    uncertainty_score{i}=scores;
    %% plot highest 100
    clf;
    [val,y]=maxk(scores,100);
    uncertainty_score_high{i}=val;
    score_ids_high{i}=id(y);
    clf;
    scatter(cs(id,1),cs(id,2),[],plotColors(preds(id(1)),:));
    hold on;
    scatter(cs(id(y),1),cs(id(y),2),'k*');
    xlim([0 43054]); %for S1
    ylim([0 29398]);
    set(gca,'xtick',[]);
    set(gca,'ytick',[]);
    set(gca,'xdir','reverse','ydir','reverse');
    saveas(gcf,fullfile(output_folder,'iterations',strcat('uncertainty_score_split_merge_iter_',num2str(iter),'_',num2str(i),'_cluster_',num2str(preds(id(1))),'.png')));

end

end

