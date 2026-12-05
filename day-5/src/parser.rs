use crate::button::Button;
use crate::error::Day5Error;
use crate::error::Day5Error::{UnexpectedEof, UnexpectedToken};
use crate::lexer::Lexer;
use crate::token::Token;
use std::iter::Peekable;

macro_rules! expect_token {
    ($lexer:expr, $token:pat, $ret:expr) => {
        match $lexer.next() {
            Some(Ok((_, $token))) => Ok($ret),
            Some(Ok((range, token))) => Err(Day5Error::UnexpectedToken(range, token)),
            Some(Err(err)) => Err(err),
            None => Err(UnexpectedEof),
        }
    };
}

pub struct Parser<'a> {
    lexer: Peekable<Lexer<'a>>,
}

impl<'a> Parser<'a> {
    pub fn new(lexer: Lexer<'a>) -> Self {
        Parser {
            lexer: lexer.peekable(),
        }
    }

    fn parse_button(&mut self) -> Result<Button, Day5Error> {
        expect_token!(self.lexer, Token::LBracket, ())?;

        let button = match self.lexer.next() {
            Some(Ok((_, Token::Number(first)))) => {
                if self
                    .lexer
                    .next_if(|token| matches!(token, Ok((_, Token::Arrow))))
                    .is_some()
                {
                    let second = expect_token!(self.lexer, Token::Number(num), num)?;
                    Ok(Button::Replace(first, second))
                } else {
                    Ok(Button::Append(first))
                }
            }
            Some(Ok((_, Token::Asterisk))) => {
                expect_token!(self.lexer, Token::Number(num), Button::Multiply(num))
            }
            Some(Ok((_, Token::Slash))) => {
                expect_token!(self.lexer, Token::Number(num), Button::Divide(num))
            }
            Some(Ok((_, Token::Oct))) => Ok(Button::Oct),
            Some(Ok((_, Token::Bksp))) => Ok(Button::Bksp),
            Some(Ok((range, token))) => Err(UnexpectedToken(range, token)),
            Some(Err(err)) => Err(err),
            None => Err(UnexpectedEof),
        }?;

        expect_token!(self.lexer, Token::RBracket, ())?;

        Ok(button)
    }
}

impl Iterator for Parser<'_> {
    type Item = Result<Button, Day5Error>;

    fn next(&mut self) -> Option<Self::Item> {
        match self.lexer.peek() {
            Some(_) => Some(self.parse_button()),
            None => None,
        }
    }
}
