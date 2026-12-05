use crate::token::Token;
use std::ops::RangeInclusive;

#[derive(Debug)]
pub enum Day5Error {
    UnexpectedCharacter(usize, char),
    UnexpectedToken(RangeInclusive<usize>, Token),
    UnexpectedEof,
    NumberTooLarge(RangeInclusive<usize>, String),
    UnknownKeyword(RangeInclusive<usize>, String),
}
