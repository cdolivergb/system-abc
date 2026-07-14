FUNCTION-POOL fk_dunn_db.                   "MESSAGE-ID ..

DATA  gt_fkkmako_to_be_reversed TYPE TABLE OF fkkmako.
DATA  gt_fkkmaze_to_be_reversed TYPE TABLE OF fkkmaze.
DATA  gt_fkkmaze_0_to_be_reversed TYPE TABLE OF fkkmaze.

TYPES: BEGIN OF  dfkkcoma_key ,
                 laufi TYPE dfkkcoma-laufi,
                 laufd TYPE dfkkcoma-laufd,
                 cokey TYPE dfkkcoma-cokey,
       END OF dfkkcoma_key.
DATA gt_dfkkcoma_to_be_reversed TYPE TABLE OF dfkkcoma_key.

* Only to be used by FKK_DUNNING_LINE_SPLIT
DATA  gt_fkkmaze_update TYPE TABLE OF fkkmaze.
DATA  gv_update_task    TYPE boole-boole.
*
* Dunning Exclusions
DATA  gt_fkkmaex TYPE TABLE OF fkkmaex.
