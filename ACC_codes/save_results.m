function [prev_preds,ML_labeled,CL_labeled,ml_fullfiled_frac,cl_fullfiled_frac,num_cluster,free_energy] = save_results(preds_clean,probs_clean,free_energy,ML,CL,call,iter,plotColors,im1,output_folder,ML_labeled,CL_labeled,ml_fullfiled_frac,cl_fullfiled_frac,num_cluster,free_energy)
    
    %save stats
    [ml_constrained,cl_constrained]=percent_constrained(preds_clean,ML,CL);

     ML_labeled(iter)=size(ML,1);
     CL_labeled(iter)=size(CL,1);
     ml_fullfiled_frac(iter)=ml_constrained;
     cl_fullfiled_frac(iter)=cl_constrained;

     num_cluster(iter) = length(unique(preds_clean));
     free_energy(iter) = free_energy;
     
    title([num2str(num_cluster(iter)),'Clusters found']);
    saveas(gcf,fullfile(output_folder,strcat('clusters_iter_',num2str(iter),'.png')));
    writeNPY(preds_clean,fullfile(output_folder,strcat('preds_iter_',num2str(iter),'.npy')));
    writeNPY(probs_clean,fullfile(output_folder,strcat('probs_iter_',num2str(iter),'.npy')));

    
end

