free_energy_fixed=[48570       17021       14051        6994        6990        6994        6992];
p1=plot(0:6,free_energy_fixed,'-o');
set(p1, 'markerfacecolor', get(p1, 'color'));
ax=gca;
ax.XTick = unique( round(ax.XTick));
xlabel('Iterations')
ylabel('Free Energy')
xlim([0,7]);
ylim([0,50000]);

nmi_fixed=[0.8528    0.8820    0.9723    1.0000];
p1=plot(0:3,nmi_fixed,'-o');
set(p1, 'markerfacecolor', get(p1, 'color'));
ax=gca;
ax.XTick = unique( round(ax.XTick));
xlabel('Iterations')
ylabel('Normalized Mutual Information')
xlim([0,3]);
ylim([0,1]);


l1=plot(0:3,cluster_scores_all(:,1),'-ro');
set(l1, 'markerfacecolor', get(l1, 'color'));
hold on;
l2=plot(0:3,cluster_scores_all(:,2),'-go');
set(l2, 'markerfacecolor', get(l2, 'color'));
hold on;
l3=plot(0:3,cluster_scores_all(:,3),'-mo');
set(l3, 'markerfacecolor', get(l3, 'color'));
hold on;
l4=plot(0:3,cluster_scores_all(:,4),'-bo');
set(l4, 'markerfacecolor', get(l4, 'color'));
hold on;
legend('Layer 2+3','Layer 4','Layer 5','Layer 6');
ylabel('Layer Evaluation Score')
ax=gca;
ax.XTick = unique( round(ax.XTick));
xlabel('Iterations')
xlim([0,3]);
ylim([0,1]);

constraints=[0 5 12 29];
p1=plot(0:3,constraints,'-o');
set(p1, 'markerfacecolor', get(p1, 'color'));
ax=gca;
ax.XTick = unique( round(ax.XTick));
xlabel('Iterations')
ylabel('Number of Labels by User')
xlim([0,3]);
ylim([0,30]);

