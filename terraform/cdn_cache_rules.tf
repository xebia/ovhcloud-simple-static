variable "cdn_cache_rules" {
  description = "List of cache rules for the CDN. Each rule is an object with 'pattern' and 'ttl' (in seconds)."
  type = list(object({
    pattern = string
    ttl     = number
  }))
  default = [
    { pattern = "*.css"   , ttl = 86400   }, # 24 hours
    { pattern = "*.js"    , ttl = 86400   }, # 24 hours
    { pattern = "*.png"   , ttl = 604800  }, # 7 days
    { pattern = "*.jpg"   , ttl = 604800  }, # 7 days
    { pattern = "*.jpeg"  , ttl = 604800  }, # 7 days
    { pattern = "*.gif"   , ttl = 604800  }, # 7 days
    { pattern = "*.svg"   , ttl = 604800  }, # 7 days
    { pattern = "*.ico"   , ttl = 604800  }, # 7 days
    { pattern = "*.woff"  , ttl = 2592000 }, # 30 days
    { pattern = "*.woff2" , ttl = 2592000 }, # 30 days
    { pattern = "*.ttf"   , ttl = 2592000 }, # 30 days
    { pattern = "*.eot"   , ttl = 2592000 }  # 30 days
  ]
} 