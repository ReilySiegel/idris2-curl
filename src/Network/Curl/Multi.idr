module Network.Curl.Multi

import Data.Linear.Deferred
import System.Posix.Poll
import Data.Array.Mutable
import FS
import IO.Async.Posix

data What = CURL_POLL_IN | CURL_POLL_OUT | CURL_POLL_INOUT | CURL_POLL_REMOVE

record SocketInfo where
  fd : Nat
  event : Fiber es PollEvent

record Multi where
  maxFiles  : Nat
  sockets   : IOArray maxFiles $ AsyncStream e [] PollEvent

maybeRace : List (Async e es a) -> Async e es $ Maybe a
maybeRace xs = race Nothing $ map (map Just) xs

pollSockets : PollH e => {n : _} -> IOArray n (Maybe PollEvent) -> Async e es $ Maybe PollPair
pollSockets s = hrace $ go n
  where
    go : (k : Nat) -> (x : Ix k n) => List $ Async e es $ PollPair
