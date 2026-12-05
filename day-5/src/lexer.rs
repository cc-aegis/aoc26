use crate::error::Day5Error;
use crate::error::Day5Error::UnexpectedEof;
use crate::token::Token;
use std::iter::{Enumerate, Peekable};
use std::ops::RangeInclusive;
use std::str::Chars;

pub struct Lexer<'a> {
    src: Peekable<Enumerate<Chars<'a>>>,
}

impl<'a> Lexer<'a> {
    pub fn new(src: &'a str) -> Self {
        Lexer {
            src: src.chars().enumerate().peekable(),
        }
    }

    fn skip_whitespace(&mut self) {
        while self.src.next_if(|&(_, c)| c.is_whitespace()).is_some() {}
    }

    fn parse_number(&mut self) -> Option<Result<(RangeInclusive<usize>, Token), Day5Error>> {
        let mut result = String::new();
        let start = self.src.peek()?.0;
        let mut end = start;
        while let Some((idx, c)) = self.src.next_if(|(_, c)| c.is_ascii_digit()) {
            result.push(c);
            end = idx;
        }
        match result.parse::<u8>() {
            Ok(num) => Some(Ok((start..=end, Token::Number(num)))),
            Err(_) => Some(Err(Day5Error::NumberTooLarge(start..=end, result))),
        }
    }

    fn parse_keyword(&mut self) -> Option<Result<(RangeInclusive<usize>, Token), Day5Error>> {
        let mut result = String::new();
        let start = self.src.peek()?.0;
        let mut end = start;
        while let Some((idx, c)) = self.src.next_if(|(_, c)| c.is_ascii_alphabetic()) {
            result.push(c);
            end = idx;
        }
        match result.as_str() {
            "oct" => Some(Ok((start..=end, Token::Oct))),
            "bksp" => Some(Ok((start..=end, Token::Bksp))),
            _ => Some(Err(Day5Error::UnknownKeyword(start..=end, result))),
        }
    }

    fn parse_operator(&mut self) -> Option<Result<(RangeInclusive<usize>, Token), Day5Error>> {
        match self.src.next()? {
            (idx, '[') => Some(Ok((idx..=idx, Token::LBracket))),
            (idx, ']') => Some(Ok((idx..=idx, Token::RBracket))),
            (idx, '*') => Some(Ok((idx..=idx, Token::Asterisk))),
            (idx, '/') => Some(Ok((idx..=idx, Token::Slash))),
            (start, '-') => match self.src.next() {
                Some((end, '>')) => Some(Ok((start..=end, Token::Arrow))),
                Some((end, c)) => Some(Err(Day5Error::UnexpectedCharacter(end, c))),
                None => Some(Err(UnexpectedEof)),
            },
            (idx, c) => Some(Err(Day5Error::UnexpectedCharacter(idx, c))),
        }
    }
}

impl Iterator for Lexer<'_> {
    type Item = Result<(RangeInclusive<usize>, Token), Day5Error>;

    fn next(&mut self) -> Option<Self::Item> {
        self.skip_whitespace();

        match self.src.peek() {
            Some(&(_, c)) if c.is_ascii_digit() => self.parse_number(),
            Some(&(_, c)) if c.is_ascii_alphabetic() => self.parse_keyword(),
            Some(_) => self.parse_operator(),
            None => None,
        }
    }
}
