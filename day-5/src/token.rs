#[derive(Debug)]
pub enum Token {
    LBracket,
    RBracket,
    Number(u8),
    Asterisk,
    Slash,
    Arrow,
    Oct,
    Bksp,
}