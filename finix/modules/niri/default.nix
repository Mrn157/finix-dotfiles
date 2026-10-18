{ inputs, ... }:

{

hjem = {
    extraModules = [
      inputs.hjem-rum.hjemModules.default
    ];
    clobberByDefault = true;
    users = {
      mrn1 = {
        enable = true;

        files = {

	 # Niri Setup
	 ".config/niri" = {
	   source = ../niri;
           clobber = true;
	 };

       };
     };
   };
 };
}


