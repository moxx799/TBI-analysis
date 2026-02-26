function show_clusters(call, preds_clean,plotColors,im1)
    close all;
    unique_preds=unique(preds_clean);
    %% show clusters
    k=ceil(sqrt(length(unique_preds)));
    c=ceil(length(unique_preds)/k);
    r=ceil(length(unique_preds)/c);
    plotcnt=1;
    clf;
    for i=1:length(unique_preds)
        subplot_tight(c,r,plotcnt);
        imshow(im1);
        hold on
        call_i=call(:,preds_clean==unique_preds(i));
        h1=plot(call_i(1,:),call_i(2,:),'o','Color',plotColors(unique_preds(i),:),'MarkerSize',2);
        %scatter(call_j(1,:),call_j(2,:),[],plotColors(unique_preds(j)));
        set(h1, 'markerfacecolor', get(h1, 'color'));
        title(['Cluster ',num2str(unique_preds(i))]);
        plotcnt=plotcnt+1;
    end
    set(gcf,'units','normalized','outerposition',[0 0 1 1]);

end

