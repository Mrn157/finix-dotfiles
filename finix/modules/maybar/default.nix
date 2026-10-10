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

	 # Maybar Setup
  	 ".config/maybar" = { 
	  source = ../maybar;
          clobber = true;
	 };

       };
     };
   };
 };
}





