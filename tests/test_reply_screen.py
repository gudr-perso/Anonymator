from anonymator.pseudonyms import PseudonymTable
from anonymator.referential import Referential
from anonymator.ui.reply_screen import ReplyScreen


def _ecran():
    return ReplyScreen(PseudonymTable(Referential.load_default()),
                       on_home=lambda: None, on_back=lambda: None)


def test_boutons_sur_grille_ressemblent_a_des_boutons(qtbot):
    """Les boutons secondaires posés sur la grille utilisent le style #onGrid
    (fond et bordure) au lieu de #ghost, qui ressemble à un lien."""
    s = _ecran(); qtbot.addWidget(s)
    for btn in (s.btn_back, s.btn_clear, s.btn_copy, s.btn_export):
        assert btn.objectName() == "onGrid", btn.text()
