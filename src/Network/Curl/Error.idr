module Network.Curl.Error

record CurlCode where
  constructor CC
  code : Bits32
