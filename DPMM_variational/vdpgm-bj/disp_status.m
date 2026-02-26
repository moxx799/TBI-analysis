function disp_status(free_energy, hp_posterior, opts)

if isequal(opts.algorithm, 'vdp')
  Nc = hp_posterior.true_Nc;
else
  Nc = hp_posterior.Nc;
end
% disp(['F=' num2str(free_energy) ';   Nc=[' num2str(Nc, ' %0.5g ') '];']);
  